#include "CMultitouch.h"

#include <dlfcn.h>

static const char *const kFramework =
    "/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport";

bool CMultitouchStart(MTFrameCallback callback) {
    void *library = dlopen(kFramework, RTLD_NOW);
    if (!library) return false;

    void *(*createDefault)(void) = (void *(*)(void))dlsym(library, "MTDeviceCreateDefault");
    void (*registerCallback)(void *, MTFrameCallback) =
        (void (*)(void *, MTFrameCallback))dlsym(library, "MTRegisterContactFrameCallback");
    int32_t (*start)(void *, int32_t) = (int32_t (*)(void *, int32_t))dlsym(library, "MTDeviceStart");
    if (!createDefault || !registerCallback || !start) return false;

    void *device = createDefault();
    if (!device) return false;
    registerCallback(device, callback);
    return start(device, 0) == 0;
}
