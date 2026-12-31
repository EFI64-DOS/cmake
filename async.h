// SPDX-License-Identifier: MIT
#include "uv.h"
#include "internal.h"
// Select the pipe fallback after libuv's ABI headers have been processed.
#undef __linux__
