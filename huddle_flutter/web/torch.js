// The phone's light, for the party's flash pattern at Meet. Browsers only
// allow it through the camera, so the camera is opened but no picture is ever
// shown, kept or sent.
(function () {
  let track = null;
  let want = false;
  let lit = false;
  let busy = false;
  let turn = 0;
  const wait = (ms) => new Promise((done) => setTimeout(done, ms));
  const open = (video) =>
    navigator.mediaDevices.getUserMedia({ video, audio: false });

  async function hasTorch(candidate) {
    // Some phones only report the light a moment after the camera opens.
    for (let i = 0; i < 6; i++) {
      if (candidate.getCapabilities && candidate.getCapabilities().torch) {
        return true;
      }
      await wait(100);
    }
    return false;
  }

  // One change at a time, always ending on the newest one asked for.
  async function apply() {
    if (busy) return;
    busy = true;
    try {
      while (track && want !== lit) {
        const next = want;
        await track.applyConstraints({ advanced: [{ torch: next }] });
        lit = next;
      }
    } catch (_) {
      // The camera was taken away. Stopping clears up.
    } finally {
      busy = false;
    }
  }

  window.huddleTorch = {
    // Phones and tablets with a camera. Whether it has a light is only known
    // once its owner allows it.
    maybe: () =>
      !!(navigator.mediaDevices && navigator.mediaDevices.getUserMedia) &&
      navigator.maxTouchPoints > 0 &&
      matchMedia('(pointer: coarse)').matches,

    // '' when ready, otherwise 'denied' or 'none'.
    start: async () => {
      window.huddleTorch.stop();
      const mine = ++turn;
      try {
        const tried = new Set();
        let stream = await open({ facingMode: { ideal: 'environment' } });
        for (;;) {
          const found = stream.getVideoTracks()[0];
          tried.add(found.getSettings().deviceId);
          if (await hasTorch(found)) {
            // Left the screen while the browser was still asking.
            if (mine !== turn) {
              found.stop();
              return 'none';
            }
            track = found;
            return '';
          }
          found.stop();
          // Phones with several back cameras tie the light to one of them.
          const next = (await navigator.mediaDevices.enumerateDevices()).find(
            (d) =>
              d.kind === 'videoinput' &&
              !tried.has(d.deviceId) &&
              !/front|user/i.test(d.label),
          );
          if (!next || tried.size > 4 || mine !== turn) return 'none';
          stream = await open({ deviceId: { exact: next.deviceId } });
        }
      } catch (error) {
        return error && error.name === 'NotAllowedError' ? 'denied' : 'none';
      }
    },

    set: (on) => {
      want = on;
      apply();
    },

    // Closing the camera also puts the light out.
    stop: () => {
      turn++;
      want = false;
      lit = false;
      if (track) track.stop();
      track = null;
    },
  };
})();
