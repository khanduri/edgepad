#ifndef CMULTITOUCH_H
#define CMULTITOUCH_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

// Apple does not document MultitouchSupport. This layout comes from public reverse engineering
// and may stop matching after a macOS update.
typedef struct {
    float x, y, velocityX, velocityY;
} MTVector;

typedef struct {
    int32_t frame;
    double timestamp;
    int32_t identifier;
    int32_t state;
    int32_t fingerID;
    int32_t handID;
    MTVector normalized;
    float totalPressure;
    int32_t unknown1;
    float angle, majorAxis, minorAxis;
    MTVector absolute;
    int32_t unknown2, unknown3;
    float density;
} MTTouch;

_Static_assert(offsetof(MTTouch, normalized) == 32, "unexpected MTTouch layout");
_Static_assert(sizeof(MTTouch) == 96, "unexpected MTTouch size");

typedef void (*MTFrameCallback)(void *device, const MTTouch *touches, int32_t count, double timestamp, int32_t frame);

/// Starts sending frames from the main trackpad. Returns false if macOS offers no trackpad to read.
bool CMultitouchStart(MTFrameCallback callback);

#endif
