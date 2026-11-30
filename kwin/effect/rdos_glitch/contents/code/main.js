/*
 * RD-OS Glitch: window open/close animation for KWin 6.
 * Open: fade in with a brightness flash and a short horizontal jitter.
 * Close: collapse vertically into a line, like a CRT switching off.
 * SPDX-License-Identifier: MIT
 */
"use strict";

const OPEN_MS = 260;
const CLOSE_MS = 200;

function isManaged(window) {
    // only real application windows and dialogs; skip popups, OSDs, the desktop, panels
    return (window.normalWindow || window.dialog) && !window.skipsCloseAnimation;
}

function onWindowAdded(window) {
    if (effects.hasActiveFullScreenEffect || !window.visible || !isManaged(window)) return;
    if (!effect.grab(window, Effect.WindowAddedGrabRole)) return;
    window.rdosOpen = animate({
        window: window,
        duration: OPEN_MS,
        animations: [
            { type: Effect.Opacity, from: 0.0, to: 1.0, curve: QEasingCurve.OutQuad },
            { type: Effect.Brightness, from: 1.8, to: 1.0, curve: QEasingCurve.OutCubic },
            // jitter: three short constant horizontal offsets
            { type: Effect.Translation, from: { value1: -14, value2: 0 }, to: { value1: -14, value2: 0 }, duration: 45 },
            { type: Effect.Translation, from: { value1: 10, value2: 0 },  to: { value1: 10, value2: 0 },  duration: 40, delay: 70 },
            { type: Effect.Translation, from: { value1: -5, value2: 0 },  to: { value1: -5, value2: 0 },  duration: 35, delay: 140 }
        ]
    });
}

function onWindowClosed(window) {
    if (effects.hasActiveFullScreenEffect || !window.visible || !isManaged(window)) return;
    if (!effect.grab(window, Effect.WindowClosedGrabRole)) return;
    if (window.rdosOpen) cancel(window.rdosOpen);
    window.rdosClose = animate({
        window: window,
        duration: CLOSE_MS,
        animations: [
            { type: Effect.Scale, from: { value1: 1.0, value2: 1.0 }, to: { value1: 1.04, value2: 0.02 }, curve: QEasingCurve.InCubic },
            { type: Effect.Brightness, from: 1.0, to: 2.0, curve: QEasingCurve.InQuad },
            { type: Effect.Opacity, from: 1.0, to: 0.0, curve: QEasingCurve.InQuint }
        ]
    });
}

effects.windowAdded.connect(onWindowAdded);
effects.windowClosed.connect(onWindowClosed);
