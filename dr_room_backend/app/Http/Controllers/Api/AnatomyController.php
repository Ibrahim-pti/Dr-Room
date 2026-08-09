<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;

class AnatomyController extends Controller
{
    /** Wikipedia summaries are effectively static; refetching them per request
     *  cost ~27 round trips on every body-map open. */
    private const CACHE_TTL = 60 * 60 * 24 * 7; // 7 days

    /**
     * Which body system each organ key belongs to. Drives /anatomy/systems.
     */
    private array $systemMap = [
        'nervous'        => ['head'],
        'circulatory'    => ['heart'],
        'respiratory'    => ['lungs', 'neck'],
        'digestive'      => ['stomach', 'small_intestine', 'large_intestine', 'jaw'],
        'hepatic'        => ['liver', 'gallbladder', 'pancreas', 'spleen'],
        'renal_urinary'  => ['kidneys'],
        'endocrine'      => ['thyroid'],
        'muscular'       => ['face', 'shoulder', 'chest_muscle', 'biceps', 'forearm', 'abs', 'quadriceps', 'shin', 'calf'],
        'skeletal'       => ['ribs', 'pelvis', 'knee', 'feet'],
    ];

    private array $systemLabels = [
        'nervous'       => 'Nervous',
        'circulatory'   => 'Circulatory',
        'respiratory'   => 'Respiratory',
        'digestive'     => 'Digestive',
        'hepatic'       => 'Hepatic',
        'renal_urinary' => 'Renal/Urinary',
        'endocrine'     => 'Endocrine',
        'muscular'      => 'Muscular',
        'skeletal'      => 'Skeletal',
    ];

    /**
     * Map of 27 detailed anatomical body parts to Wikipedia REST API titles
     */
    private array $organWikiMap = [
        'head' => 'Human_brain',
        'face' => 'Facial_muscles',
        'jaw' => 'Human_jaw',
        'neck' => 'Neck',
        'thyroid' => 'Thyroid',
        'shoulder' => 'Deltoid_muscle',
        'chest_muscle' => 'Pectoralis_major',
        'heart' => 'Heart',
        'lungs' => 'Lung',
        'ribs' => 'Rib_cage',
        'biceps' => 'Biceps',
        'forearm' => 'Forearm',
        'liver' => 'Liver',
        'stomach' => 'Stomach',
        'pancreas' => 'Pancreas',
        'spleen' => 'Spleen',
        'gallbladder' => 'Gallbladder',
        'kidneys' => 'Kidney',
        'abs' => 'Rectus_abdominis_muscle',
        'small_intestine' => 'Small_intestine',
        'large_intestine' => 'Large_intestine',
        'pelvis' => 'Pelvis',
        'quadriceps' => 'Quadriceps_femoris_muscle',
        'knee' => 'Knee',
        'shin' => 'Tibialis_anterior_muscle',
        'calf' => 'Gastrocnemius_muscle',
        'feet' => 'Foot',
    ];

    /**
     * The body systems and which organs sit under each one.
     */
    public function systems(): JsonResponse
    {
        $systems = [];

        foreach ($this->systemMap as $key => $organKeys) {
            $systems[] = [
                'id' => $key,
                'name' => $this->systemLabels[$key],
                'organs' => array_values(array_filter(
                    $organKeys,
                    fn ($organ) => isset($this->organWikiMap[$organ])
                )),
            ];
        }

        return response()->json([
            'status' => 'success',
            'count' => count($systems),
            'data' => $systems,
        ]);
    }

    /**
     * Fetch complete 27-part detailed doctor-grade anatomical dataset.
     *
     * The 27 Wikipedia lookups run as one concurrent pool and the assembled
     * result is cached, so a cold call costs one round trip instead of 27
     * sequential ones and warm calls touch the network not at all.
     */
    public function organs(Request $request): JsonResponse
    {
        $organsData = Cache::remember(
            'anatomy:organs:v1',
            self::CACHE_TTL,
            fn () => $this->fetchOrgans()
        );

        // Never cache an empty payload — a transient network failure would
        // otherwise leave the body map blank for the next 7 days.
        if (empty($organsData)) {
            Cache::forget('anatomy:organs:v1');
        }

        return response()->json([
            'status' => 'success',
            'source' => 'Anatomy Arts USA & Wikipedia REST API (27 Detailed Parts)',
            'count' => count($organsData),
            'data' => $organsData
        ]);
    }

    /**
     * @return array<string, array<string, mixed>>
     */
    private function fetchOrgans(): array
    {
        $responses = Http::pool(fn ($pool) => array_map(
            fn ($key) => $pool->as($key)
                ->withHeaders(['User-Agent' => 'DrRoomApp/1.0 (https://drroom.app; contact@drroom.app)'])
                ->timeout(8)
                ->get("https://en.wikipedia.org/api/rest_v1/page/summary/{$this->organWikiMap[$key]}"),
            array_keys($this->organWikiMap)
        ));

        $organsData = [];

        foreach ($this->organWikiMap as $key => $wikiTitle) {
            $response = $responses[$key] ?? null;

            // A failed leg of the pool comes back as the exception itself
            // rather than a response, so guard on the type before using it.
            if (!$response instanceof \Illuminate\Http\Client\Response || !$response->successful()) {
                continue;
            }

            $data = $response->json();
            $extract = $data['extract'] ?? '';
            $sentences = array_values(array_filter(explode('. ', $extract)));

            $organsData[$key] = [
                'id' => $key,
                'title' => $data['title'] ?? ucfirst(str_replace('_', ' ', $key)),
                'description' => $data['description'] ?? ($sentences[0] ?? $extract),
                'imageUrl' => $data['thumbnail']['source'] ?? ($data['originalimage']['source'] ?? ''),
                'wikiUrl' => $data['content_urls']['desktop']['page'] ?? "https://en.wikipedia.org/wiki/{$wikiTitle}",
                'latin' => $data['description'] ?? 'Anatomical Structure',
                'specialist' => 'Anatomy Arts USA & Medical REST API',
                'stats' => [
                    ['value' => 'Detailed', 'label' => 'Anatomy', 'icon' => 'medical_information'],
                    ['value' => 'Verified', 'label' => 'Clinical', 'icon' => 'verified'],
                    ['value' => 'Wikipedia', 'label' => 'Source', 'icon' => 'public'],
                    ['value' => 'REST v1', 'label' => 'API', 'icon' => 'api'],
                ],
                'functions' => count($sentences) > 0 ? $sentences : [$extract],
                'fact' => $extract,
                'anatomy_details' => [
                    'Anatomical Region' => $data['title'] ?? '',
                    'Medical Description' => $data['description'] ?? '',
                    'Detailed Extract' => $extract,
                    'Reference Link' => $data['content_urls']['desktop']['page'] ?? '',
                ]
            ];
        }

        return $organsData;
    }
}
