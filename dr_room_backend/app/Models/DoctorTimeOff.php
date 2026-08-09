<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * A window a doctor has blocked out (leave, conference, surgery day).
 *
 * Distinct from DoctorSchedule, which is the recurring weekly pattern — this
 * is a one-off range that removes slots the weekly pattern would otherwise
 * offer.
 */
class DoctorTimeOff extends Model
{
    protected $fillable = [
        'doctor_id',
        'start_datetime',
        'end_datetime',
        'reason',
    ];

    protected function casts(): array
    {
        return [
            'start_datetime' => 'datetime',
            'end_datetime' => 'datetime',
        ];
    }

    public function doctor(): BelongsTo
    {
        return $this->belongsTo(Doctor::class);
    }
}
