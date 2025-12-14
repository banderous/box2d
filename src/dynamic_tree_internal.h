// SPDX-FileCopyrightText: 2023 Erin Catto
// SPDX-License-Identifier: MIT

#pragma once

#include "box2d/collision.h"

// Internal helpers for engine code paths that do not need performance counters.
// These are not part of the public API and may change without notice.

void b2DynamicTree_QueryNoStats( const b2DynamicTree* tree, b2AABB aabb, uint64_t maskBits, b2TreeQueryCallbackFcn* callback,
								 void* context );
