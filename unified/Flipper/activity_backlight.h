#pragma once
#include <stdbool.h>
#include <stdint.h>

typedef struct {
    bool issued, observed;
    uint32_t last_wake;
    int sequence, buttons;
} ActivityBacklight;

static inline bool activity_wake_due(ActivityBacklight* state, bool activity, uint32_t now, uint32_t interval) {
    if(!activity || (state->issued && now-state->last_wake<interval)) return false;
    state->last_wake=now;
    state->issued=true;
    return true;
}

static inline bool activity_observed(ActivityBacklight* state, int sequence, int kind, int buttons, int wheel_x, int wheel_y) {
    bool new_event=!state->observed || state->sequence!=sequence;
    bool changed=state->observed && state->buttons!=buttons;
    state->observed=true;
    state->sequence=sequence;
    state->buttons=buttons;
    return changed || (kind==5 && (wheel_x || wheel_y)) ||
        (new_event && (kind==2 || kind==3 || kind==6));
}
