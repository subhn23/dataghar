// Compiles a dart2wasm-generated main module from `source` which can then
// be instantiated via the `instantiate` method.
//
// `source` needs to be a `Response` object (or promise thereof) e.g. created
// via the `fetch()` JS API.
export async function compileStreaming(source) {
  const builtins = {builtins: ['js-string'], importedStringConstants: ''};
  return new CompiledApp(
      await _compileStreaming(source, builtins), builtins);
}

// Compiles a dart2wasm-generated wasm module from `bytes` which is then
// instantiable via the `instantiate` method.
export async function compile(bytes) {
  const builtins = {builtins: ['js-string'], importedStringConstants: ''};
  return new CompiledApp(await WebAssembly.compile(bytes, builtins), builtins);
}

let _isCompileStreamingSupported;
async function _compileStreaming(source, builtins) {
  _isCompileStreamingSupported ??= WebAssembly.compileStreaming(
    new Response(
      new Uint8Array([0,97,115,109,1,0,0,0,1,4,1,96,0,0,2,23,1,14,119,97,115,109,58,106,115,45,115,116,114,105,110,103,4,99,97,115,116,0,0]),
      {headers: {'Content-Type': 'application/wasm'}},
    ),
    builtins,
  ).then(() => false, (e) => e instanceof WebAssembly.CompileError);
  if (await _isCompileStreamingSupported) {
    return WebAssembly.compileStreaming(source, builtins);
  }
  return WebAssembly.compile(await (await source).arrayBuffer(), builtins);
}

class CompiledApp {
  constructor(module, builtins) {
    this.module = module;
    this.builtins = builtins;
  }

  // The second argument is an options object containing:
  // `loadDeferredModules` is a JS function that takes an array of module names
  //   matching wasm files produced by the dart2wasm compiler. It also takes a
  //   callback that should be invoked for each loaded module with 2 arguments:
  //   (1) the module name, (2) the loaded module in a format supported by
  //   `WebAssembly.compile` or `WebAssembly.compileStreaming`. The callback
  //   returns a Promise that resolves when the module is instantiated.
  //   loadDeferredModules should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  // `loadDeferredId` is a JS function that takes load ID produced by the
  //   compiler when the `use-load-ids` option is passed. Each load ID maps to
  //   one or more wasm files as specified in the emitted JSON file. It also
  //   takes a callback that should be invoked for each loaded module with 2
  //   arguments: (1) the module name, (2) the loaded module in a format
  //   supported by `WebAssembly.compile` or `WebAssembly.compileStreaming`.
  //   The callback returns a Promise that resolves when the module is
  //   instantiated.
  //   loadDeferredId should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  async instantiate(additionalImports, {loadDeferredModules, loadDeferredId} = {}) {
    let dartInstance;

    // Prints to the console
    function printToConsole(value) {
      if (typeof dartPrint == "function") {
        dartPrint(value);
        return;
      }
      if (typeof console == "object" && typeof console.log != "undefined") {
        console.log(value);
        return;
      }
      if (typeof print == "function") {
        print(value);
        return;
      }

      throw "Unable to print message: " + value;
    }

    // A special symbol attached to functions that wrap Dart functions.
    const jsWrappedDartFunctionSymbol = Symbol("JSWrappedDartFunction");

    function finalizeWrapper(dartFunction, wrapped) {
      wrapped.dartFunction = dartFunction;
      wrapped[jsWrappedDartFunctionSymbol] = true;
      return wrapped;
    }

    // Imports
    const dart2wasm = {
            AB: x0 => new Uint8Array(x0),
      AC: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      AD: x0 => x0.height,
      AE: x0 => x0.computedStyleMap(),
      AF: x0 => x0.clientX,
      AG: o => Object.keys(o),
      AH: (x0,x1) => x0.dispatchEvent(x1),
      AI: x0 => x0.fontFallbackBaseUrl,
      AJ: x0 => x0.remote,
      AK: x0 => x0.signalingState,
      AL: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      AM: (x0,x1,x2) => x0.sqlite3_result_int64(x1,x2),
      AN: x0 => x0.call(),
      AO: x0 => x0.length,
      AP: x0 => x0.getTracks(),
      AQ: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      AR: x0 => x0.position,
      AS: x0 => x0.body,
      B: s => printToConsole(s),
      BB: x0 => new Uint8ClampedArray(x0),
      BC: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      BD: x0 => x0.width,
      BE: (x0,x1) => x0.get(x1),
      BF: x0 => x0.changedTouches,
      BG: x0 => x0.state,
      BH: (x0,x1) => x0.createEvent(x1),
      BI: (handle) => clearInterval(handle),
      BJ: x0 => x0.local,
      BK: (x0,x1) => { x0.onicegatheringstatechange = x1 },
      BL: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      BM: (x0,x1) => x0.sqlite3_result_null(x1),
      BN: x0 => x0.instance,
      BO: (x0,x1) => x0.get(x1),
      BP: x0 => x0.stop(),
      BQ: (x0,x1,x2,x3) => x0.call(x1,x2,x3),
      BR: x0 => x0.isValid,
      BS: (x0,x1) => new OffscreenCanvas(x0,x1),
      C: Function.prototype.call.bind(Number.prototype.toString),
      CB: x0 => new Int16Array(x0),
      CC: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      CD: x0 => x0.screen,
      CE: (o, p) => p in o,
      CF: x0 => x0.key,
      CG: x0 => x0.hash,
      CH: (x0,x1,x2,x3) => x0.initEvent(x1,x2,x3),
      CI: (ms, c) =>
      setInterval(() => dartInstance.exports.$invokeCallback(c), ms),
      CJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      CK: x0 => x0.iceConnectionState,
      CL: (x0,x1) => { x0.onerror = x1 },
      CM: (x0,x1) => x0.sqlite3_value_blob(x1),
      CN: (x0,x1,x2) => x0.instantiateStreaming(x1,x2),
      CO: (x0,x1) => x0.index(x1),
      CP: (x0,x1) => { x0.transform = x1 },
      CQ: x0 => x0.text,
      CR: (x0,x1,x2,x3) => ({formats: x0,tryHarder: x1,tryRotate: x2,tryInvert: x3}),
      CS: x0 => x0.assetBase,
      D: Function.prototype.call.bind(BigInt.prototype.toString),
      DB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI16ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      DC: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      DD: o => {
        if (o === null || o === undefined) return 0;
        if (typeof(o) === 'string') return 1;
        return 2;
      },
      DE: (x0,x1) => { x0.textContent = x1 },
      DF: x0 => x0.identifier,
      DG: x0 => x0.state,
      DH: x0 => x0.readText(),
      DI: () => Date.now(),
      DJ: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      DK: x0 => x0.candidate,
      DL: x0 => new DOMException(x0),
      DM: (x0,x1) => x0.sqlite3_value_bytes(x1),
      DN: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      DO: x0 => x0.openKeyCursor(),
      DP: x0 => x0.style,
      DQ: x0 => x0.barcodeFormat,
      DR: (x0,x1,x2) => ({tryHarder: x0,tryRotate: x1,tryInvert: x2}),
      DS: x0 => x0.loader,
      E: (exn) => {
        let stackString = exn.toString();
        let frames = stackString.split('\n');
        let drop = 4;
        if (frames[0].startsWith('Error')) {
            drop += 1;
        }
        return frames.slice(drop).join('\n');
      },
      EB: x0 => new Uint16Array(x0),
      EC: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      ED: x0 => x0.tabIndex,
      EE: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      EF: x0 => x0.touches,
      EG: (x0,x1) => x0.go(x1),
      EH: x0 => x0.clipboard,
      EI: x0 => new WeakRef(x0),
      EJ: (o, a) => o === a,
      EK: x0 => x0.channel,
      EL: x0 => x0.error,
      EM: (x0,x1) => x0.sqlite3_value_text(x1),
      EN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      EO: x0 => x0.primaryKey,
      EP: x0 => x0.getVideoTracks(),
      EQ: x0 => x0.rawBytes,
      ER: () => globalThis.ZXingWASM,
      ES: () => globalThis._flutter,
      F: () => new Error().stack,
      FB: x0 => new Int32Array(x0),
      FC: (x0,x1) => x0.querySelector(x1),
      FD: (x0,x1) => x0.contains(x1),
      FE: x0 => x0.matches,
      FF: x0 => x0.pressure,
      FG: (x0,x1) => x0.querySelectorAll(x1),
      FH: (x0,x1) => x0.writeText(x1),
      FI: x0 => x0.deref(),
      FJ: x0 => x0.getSenders(),
      FK: x0 => x0.close(),
      FL: (x0,x1) => { x0.onabort = x1 },
      FM: (x0,x1) => x0.sqlite3_value_double(x1),
      FN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2,x3,x4) { return wasmFunction(f,arguments.length,x0,x1,x2,x3,x4) }),
      FO: (x0,x1,x2) => x0.open(x1,x2),
      FP: x0 => x0.getSettings(),
      FQ: x0 => x0.y,
      FR: (x0,x1) => { x0.height = x1 },
      G: s => JSON.stringify(s),
      GB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      GC: (x0,x1) => x0.item(x1),
      GD: x0 => x0.activeElement,
      GE: (x0,x1) => x0.matchMedia(x1),
      GF: x0 => x0.tiltY,
      GG: (x0,x1) => x0.requestAnimationFrame(x1),
      GH: x0 => x0.unlock(),
      GI: () => globalThis.WeakRef,
      GJ: x0 => x0.transport,
      GK: x0 => x0.close(),
      GL: (x0,x1) => { x0.oncomplete = x1 },
      GM: (x0,x1) => x0.sqlite3_value_int64(x1),
      GN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2) { return wasmFunction(f,arguments.length,x0,x1,x2) }),
      GO: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      GP: x0 => x0.facingMode,
      GQ: x0 => x0.x,
      GR: (x0,x1) => { x0.width = x1 },
      H: Function.prototype.call.bind(Number.prototype.toString),
      HB: x0 => new Uint32Array(x0),
      HC: x0 => x0.length,
      HD: x0 => x0.parentNode,
      HE: x0 => x0.matches,
      HF: x0 => x0.tiltX,
      HG: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      HH: (x0,x1) => x0.lock(x1),
      HI: (o, offsetInBytes, lengthInBytes) => {
        var dst = new ArrayBuffer(lengthInBytes);
        new Uint8Array(dst).set(new Uint8Array(o, offsetInBytes, lengthInBytes));
        return new DataView(dst);
      },
      HJ: x0 => x0.iceTransport,
      HK: (x0,x1) => x0.createAnswer(x1),
      HL: (x0,x1) => x0.objectStore(x1),
      HM: (x0,x1) => x0.sqlite3_value_type(x1),
      HN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2,x3) { return wasmFunction(f,arguments.length,x0,x1,x2,x3) }),
      HO: (x0,x1) => { x0.onupgradeneeded = x1 },
      HP: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      HQ: x0 => x0.resultPoints,
      HR: x0 => x0.height,
      I: Function.prototype.call.bind(String.prototype.indexOf),
      IB: x0 => new Float32Array(x0),
      IC: (x0,x1) => x0.querySelectorAll(x1),
      ID: x0 => x0.tagName,
      IE: o => typeof o === 'function' && o[jsWrappedDartFunctionSymbol] === true,
      IF: x0 => x0.pointerType,
      IG: x0 => x0.now(),
      IH: x0 => x0.orientation,
      II: (a, s, e) => a.slice(s, e),
      IJ: x0 => x0.transport,
      IK: () => new MessageChannel(),
      IL: (x0,x1) => x0.sqlite3_get_autocommit(x1),
      IM: (x0,x1,x2) => x0.sqlite3_extended_result_codes(x1,x2),
      IN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2,x3) { return wasmFunction(f,arguments.length,x0,x1,x2,x3) }),
      IO: x0 => ({autoIncrement: x0}),
      IP: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      IQ: x0 => x0.message,
      IR: x0 => x0.width,
      J: (s, p, i) => s.lastIndexOf(p, i),
      JB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      JC: (x0,x1) => x0.getAttribute(x1),
      JD: x0 => x0.target,
      JE: f => f.dartFunction,
      JF: x0 => x0.pointerId,
      JG: x0 => x0.performance,
      JH: (x0,x1) => x0.querySelector(x1),
      JI: (x0,x1,x2) => x0.insertBefore(x1,x2),
      JJ: x0 => x0.sctp,
      JK: x0 => new BroadcastChannel(x0),
      JL: (x0,x1) => x0.sqlite3_finalize(x1),
      JM: (x0,x1,x2,x3,x4) => x0.sqlite3_open_v2(x1,x2,x3,x4),
      JN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2) { return wasmFunction(f,arguments.length,x0,x1,x2) }),
      JO: (x0,x1,x2) => x0.createObjectStore(x1,x2),
      JP: (x0,x1) => x0.append(x1),
      JQ: x0 => x0.videoElement,
      JR: (x0,x1) => { x0.srcObject = x1 },
      K: (exn) => {
        if (exn instanceof Error) {
          return exn.stack;
        } else {
          return null;
        }
      },
      KB: x0 => new Float64Array(x0),
      KC: x0 => x0.remove(),
      KD: x0 => x0.clientY,
      KE: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      KF: x0 => x0.getCoalescedEvents(),
      KG: (d, digits) => d.toFixed(digits),
      KH: (x0,x1) => { x0.title = x1 },
      KI: x0 => x0.id,
      KJ: () => new Headers(),
      KK: x0 => globalThis.Array.isArray(x0),
      KL: (x0,x1) => x0.sqlite3_reset(x1),
      KM: x0 => x0.sqlite3_initialize(),
      KN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      KO: x0 => ({unique: x0}),
      KP: (x0,x1) => x0.createElement(x1),
      KQ: x0 => x0.decodeContinuously,
      KR: x0 => ({willReadFrequently: x0}),
      L: o => o === undefined,
      LB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF64ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      LC: (x0,x1) => x0.appendChild(x1),
      LD: x0 => x0.clientX,
      LE: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      LF: s => s.trimLeft(),
      LG: x0 => x0.maxHeight,
      LH: (x0,x1) => x0.vibrate(x1),
      LI: x0 => x0.offsetHeight,
      LJ: (x0,x1,x2) => x0.append(x1,x2),
      LK: x0 => x0.table,
      LL: x0 => x0.buffer,
      LM: (x0,x1,x2,x3) => x0.dart_sqlite3_register_vfs(x1,x2,x3),
      LN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      LO: (x0,x1,x2,x3) => x0.createIndex(x1,x2,x3),
      LP: () => globalThis.document,
      LQ: (x0,x1) => new ZXing.BrowserMultiFormatReader(x0,x1),
      LR: (x0,x1,x2) => x0.getContext(x1,x2),
      M: o => String(o),
      MB: x0 => new ArrayBuffer(x0),
      MC: (x0,x1) => x0.append(x1),
      MD: (x0,x1,x2) => x0.addEventListener(x1,x2),
      ME: (p, s, f) => p.then(s, (e) => f(e, e === undefined)),
      MF: (x0,x1) => x0[x1],
      MG: x0 => x0.maxWidth,
      MH: x0 => x0.arrayBuffer(),
      MI: x0 => x0.offsetWidth,
      MJ: (x0,x1,x2) => ({method: x0,headers: x1,body: x2}),
      MK: x0 => x0.kind,
      ML: (x0,x1) => x0.sqlite3_errstr(x1),
      MM: (x0,x1,x2) => globalThis.Atomics.wait(x0,x1,x2),
      MN: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      MO: (x0,x1) => x0.createObjectStore(x1),
      MP: (x0,x1) => { x0.onpause = x1 },
      MQ: (x0,x1) => ({width: x0,height: x1}),
      MR: () => new BarcodeDetector(),
      N: () => globalThis.Promise.resolve(),
      NB: (x0,x1,x2) => new Uint8Array(x0,x1,x2),
      NC: (x0,x1,x2,x3) => x0.setProperty(x1,x2,x3),
      ND: (x0,x1,x2) => x0.setAttribute(x1,x2),
      NE: (o, i) => o[i],
      NF: x0 => x0.index,
      NG: x0 => x0.minHeight,
      NH: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      NI: x0 => x0.stopPropagation(),
      NJ: (x0,x1,x2) => x0.fetch(x1,x2),
      NK: (x0,x1) => x0.postMessage(x1),
      NL: (x0,x1) => x0.sqlite3_errmsg(x1),
      NM: (x0,x1) => globalThis.Atomics.load(x0,x1),
      NN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2,x3) { return wasmFunction(f,arguments.length,x0,x1,x2,x3) }),
      NO: x0 => x0.oldVersion,
      NP: (x0,x1) => { x0.onplay = x1 },
      NQ: (x0,x1,x2) => ({width: x0,height: x1,facingMode: x2}),
      NR: x0 => ({formats: x0}),
      O: (x0,x1) => x0.then(x1),
      OB: (x0,x1,x2) => new DataView(x0,x1,x2),
      OC: x0 => x0.style,
      OD: (x0,x1) => x0.closest(x1),
      OE: o => o.length,
      OF: s => s.toUpperCase(),
      OG: x0 => x0.minWidth,
      OH: x0 => x0.status,
      OI: x0 => x0.disabled,
      OJ: x0 => x0.text(),
      OK: (x0,x1) => ({kind: x0,table: x1}),
      OL: (x0,x1) => x0.sqlite3_error_offset(x1),
      OM: (x0,x1,x2) => globalThis.Atomics.notify(x0,x1,x2),
      ON: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2,x3) { return wasmFunction(f,arguments.length,x0,x1,x2,x3) }),
      OO: () => globalThis.indexedDB,
      OP: (x0,x1) => { x0.controls = x1 },
      OQ: x0 => x0.facingMode,
      OR: x0 => new BarcodeDetector(x0),
      P: (c) =>
      queueMicrotask(() => dartInstance.exports.$invokeCallback(c)),
      PB: (o, p) => o[p],
      PC: x0 => x0.debugShowSemanticsNodes,
      PD: (ms, c) =>
      setTimeout(() => dartInstance.exports.$invokeCallback(c),ms),
      PE: o => {
        if (o === undefined) return 1;
        var type = typeof o;
        if (type === 'boolean') return 2;
        if (type === 'number') return 3;
        if (type === 'string') return 4;
        if (o instanceof Array) return 5;
        if (ArrayBuffer.isView(o)) {
          if (o instanceof Int8Array) return 6;
          if (o instanceof Uint8Array) return 7;
          if (o instanceof Uint8ClampedArray) return 8;
          if (o instanceof Int16Array) return 9;
          if (o instanceof Uint16Array) return 10;
          if (o instanceof Int32Array) return 11;
          if (o instanceof Uint32Array) return 12;
          if (o instanceof Float32Array) return 13;
          if (o instanceof Float64Array) return 14;
          if (o instanceof DataView) return 15;
        }
        if (o instanceof ArrayBuffer) return 16;
        // Feature check for `SharedArrayBuffer` before doing a type-check.
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
            return 17;
        }
        if (o instanceof Promise) return 18;
        return 19;
      },
      PF: x0 => x0.pop(),
      PG: (x0,x1) => x0.removeProperty(x1),
      PH: (x0,x1) => x0.fetch(x1),
      PI: (x0,x1) => { x0.min = x1 },
      PJ: x0 => x0.ok,
      PK: () => new AbortController(),
      PL: (x0,x1) => x0.sqlite3_extended_errcode(x1),
      PM: (x0,x1,x2) => globalThis.Atomics.store(x0,x1,x2),
      PN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      PO: (x0,x1) => ({name: x0,length: x1}),
      PP: (x0,x1) => { x0.muted = x1 },
      PQ: x0 => x0.height,
      PR: (x0,x1) => x0.detect(x1),
      Q: (x0,x1) => x0.didCreateEngineInitializer(x1),
      QB: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      QC: o => o,
      QD: (handle) => clearTimeout(handle),
      QE: x0 => x0.language,
      QF: x0 => x0.flags,
      QG: (x0,x1) => x0.add(x1),
      QH: x0 => x0.content,
      QI: (x0,x1) => { x0.max = x1 },
      QJ: x0 => x0.status,
      QK: () => ({}),
      QL: (x0,x1) => x0.sqlite3_step(x1),
      QM: (x0,x1,x2) => x0.setInt32(x1,x2),
      QN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      QO: (x0,x1) => x0.update(x1),
      QP: (x0,x1) => { x0.playsInline = x1 },
      QQ: x0 => x0.width,
      QR: x0 => x0.rawValue,
      R: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      RB: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      RC: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'boolean') return 1;
        return 2;
      },
      RD: x0 => x0.maxTouchPoints,
      RE: (x0,x1,x2,x3) => x0.register(x1,x2,x3),
      RF: (a, s) => a.join(s),
      RG: x0 => x0.data,
      RH: x0 => x0.document,
      RI: (x0,x1) => { x0.disabled = x1 },
      RJ: x0 => x0.type,
      RK: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      RL: (x0,x1,x2,x3,x4) => x0.dart_sqlite3_bind_blob(x1,x2,x3,x4),
      RM: (x0,x1,x2) => x0.setBigInt64(x1,x2),
      RN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      RO: x0 => x0.name,
      RP: (x0,x1) => { x0.pointerEvents = x1 },
      RQ: x0 => x0.attachStreamToVideo,
      RR: x0 => x0.format,
      S: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      SB: o => o.byteOffset,
      SC: (x0,x1) => x0.warn(x1),
      SD: x0 => x0.platform,
      SE: () => globalThis.window.FinalizationRegistry,
      SF: (x0,x1) => x0.error(x1),
      SG: (x0,x1) => x0.removeAttribute(x1),
      SH: () => typeof dartUseDateNowForTicks !== "undefined",
      SI: (x0,x1) => { x0.scrollLeft = x1 },
      SJ: x0 => x0.sdp,
      SK: (x0,x1,x2,x3) => x0.request(x1,x2,x3),
      SL: (x0,x1) => x0.dart_sqlite3_malloc(x1),
      SM: x0 => new Worker(x0),
      SN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      SO: x0 => globalThis.IDBKeyRange.only(x0),
      SP: (x0,x1) => { x0.transformOrigin = x1 },
      SQ: () => new Map(),
      SR: x0 => x0.y,
      T: (x0,x1) => ({initializeEngine: x0,autoStart: x1}),
      TB: o => o.buffer,
      TC: x0 => x0.console,
      TD: s => new Date(s * 1000).getTimezoneOffset() * 60,
      TE: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      TF: () => globalThis.console,
      TG: (x0,x1) => { x0.value = x1 },
      TH: () => Date.now(),
      TI: (x0,x1) => { x0.spellcheck = x1 },
      TJ: x0 => x0.localDescription,
      TK: x0 => x0.name,
      TL: (x0,x1,x2,x3,x4) => x0.dart_sqlite3_bind_text(x1,x2,x3,x4),
      TM: (x0,x1,x2) => new DataView(x0,x1,x2),
      TN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      TO: (x0,x1,x2) => x0.put(x1,x2),
      TP: (x0,x1) => { x0.objectFit = x1 },
      TQ: (x0,x1,x2) => x0.set(x1,x2),
      TR: x0 => x0.x,
      U: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      UB: Function.prototype.call.bind(DataView.prototype.getUint8),
      UC: () => globalThis.window,
      UD: Date.now,
      UE: x0 => new window.FinalizationRegistry(x0),
      UF: s => s.trimRight(),
      UG: (x0,x1) => { x0.value = x1 },
      UH: () => 1000 * performance.now(),
      UI: (x0,x1) => { x0.disabled = x1 },
      UJ: x0 => x0.iceGatheringState,
      UK: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      UL: (x0,x1,x2,x3) => x0.sqlite3_bind_double(x1,x2,x3),
      UM: () => globalThis.Uint8Array,
      UN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      UO: (x0,x1) => x0.getKey(x1),
      UP: (x0,x1) => { x0.width = x1 },
      UQ: (x0,x1) => x0.querySelector(x1),
      UR: x0 => x0.cornerPoints,
      V: x0 => new Promise(x0),
      VB: (b, o) => new DataView(b, o),
      VC: (o, c) => o instanceof c,
      VD: (x0,x1) => x0.contains(x1),
      VE: (x0,x1) => x0.unregister(x1),
      VF: x0 => x0.blur(),
      VG: x0 => x0.value,
      VH: x0 => new Uint8Array(x0),
      VI: (x0,x1) => x0.getRandomValues(x1),
      VJ: (x0,x1) => ({type: x0,sdp: x1}),
      VK: (o, p, v) => o[p] = v,
      VL: (x0,x1,x2,x3) => x0.sqlite3_bind_int64(x1,x2,x3),
      VM: x0 => x0.communicationBuffer,
      VN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      VO: (x0,x1) => x0.delete(x1),
      VP: (x0,x1) => { x0.height = x1 },
      VQ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      VR: x0 => x0.nextSibling,
      W: (x0,x1,x2) => x0.call(x1,x2),
      WB: (b, o, l) => new DataView(b, o, l),
      WC: (x0,x1) => x0.exec(x1),
      WD: (decoder, codeUnits) => decoder.decode(codeUnits),
      WE: x0 => x0.preventDefault(),
      WF: x0 => x0.button,
      WG: x0 => x0.selectionDirection,
      WH: (x0,x1,x2) => x0.slice(x1,x2),
      WI: () => globalThis.crypto,
      WJ: (x0,x1) => x0.setLocalDescription(x1),
      WK: (o,s,v) => o[s] = v,
      WL: x0 => globalThis.BigInt(x0),
      WM: () => globalThis.Int32Array,
      WN: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      WO: (x0,x1) => x0.put(x1),
      WP: x0 => x0.getSupportedConstraints(),
      WQ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      WR: (x0,x1) => x0.debug(x1),
      X: (constructor, args) => {
        const factoryFunction = constructor.bind.apply(
            constructor, [null, ...args]);
        return new factoryFunction();
      },
      XB: Function.prototype.call.bind(DataView.prototype.getFloat64),
      XC: x0 => x0.length,
      XD: () => new TextDecoder("utf-8", {fatal: true}),
      XE: x0 => x0.parent,
      XF: (x0,x1) => x0.prepend(x1),
      XG: x0 => x0.selectionStart,
      XH: (x0,x1) => x0.decode(x1),
      XI: l => new DataView(new ArrayBuffer(l)),
      XJ: (x0,x1) => x0.createOffer(x1),
      XK: () => Symbol("jsBoxedDartObjectProperty"),
      XL: (o, a) => o + a,
      XM: x0 => x0.byteLength,
      XN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2) { return wasmFunction(f,arguments.length,x0,x1,x2) }),
      XO: (x0,x1,x2) => x0.postMessage(x1,x2),
      XP: x0 => ({ideal: x0}),
      XQ: (x0,x1) => x0.appendChild(x1),
      XR: x0 => x0.body,
      Y: x0 => new Array(x0),
      YB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      YC: (x0,x1) => { x0.lastIndex = x1 },
      YD: () => new TextDecoder("utf-8", {fatal: false}),
      YE: x0 => x0.timeStamp,
      YF: x0 => x0.parentElement,
      YG: x0 => x0.selectionEnd,
      YH: (x0,x1) => x0.adoptText(x1),
      YI: (a, i) => a.splice(i, 1)[0],
      YJ: x0 => x0.type,
      YK: (x0,x1) => x0.call(x1),
      YL: (o, a) => o * a,
      YM: x0 => x0.synchronizationBuffer,
      YN: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      YO: x0 => x0.randomUUID(),
      YP: (x0,x1,x2) => ({width: x0,height: x1,deviceId: x2}),
      YQ: x0 => x0.head,
      YR: x0 => x0.click(),
      Z: o => [o],
      ZB: Function.prototype.call.bind(DataView.prototype.setFloat64),
      ZC: (s, m) => {
        try {
          return new RegExp(s, m);
        } catch (e) {
          return String(e);
        }
      },
      ZD: (a, i, v) => a[i] = v,
      ZE: (x0,x1) => x0.hasAttribute(x1),
      ZF: x0 => x0.innerHeight,
      ZG: x0 => x0.value,
      ZH: x0 => x0.first(),
      ZI: Function.prototype.call.bind(DataView.prototype.getBigUint64),
      ZJ: x0 => x0.sdp,
      ZK: x0 => x0.abort(),
      ZL: (x0,x1,x2) => x0.sqlite3_bind_null(x1,x2),
      ZM: (x0,x1,x2) => x0.postMessage(x1,x2),
      ZN: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      ZO: () => globalThis.crypto,
      ZP: x0 => ({video: x0}),
      ZQ: (x0,x1) => { x0.onerror = x1 },
      ZR: x0 => x0.firstChild,
      a: (o0, o1) => [o0, o1],
      aB: (t, s) => t.set(s),
      aC: o => o instanceof RegExp,
      aD: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI8ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      aE: x0 => x0.type,
      aF: x0 => x0.innerWidth,
      aG: x0 => x0.selectionDirection,
      aH: x0 => x0.next(),
      aI: () => new FileReader(),
      aJ: (x0,x1,x2,x3) => ({ordered: x0,protocol: x1,negotiated: x2,id: x3}),
      aK: x0 => x0.locks,
      aL: (x0,x1) => x0.sqlite3_bind_parameter_count(x1),
      aM: x0 => new SharedArrayBuffer(x0),
      aN: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      aO: x0 => x0.port2,
      aP: (x0,x1) => ({width: x0,height: x1}),
      aQ: (x0,x1) => x0.removeChild(x1),
      aR: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      b: (o0, o1, o2) => [o0, o1, o2],
      bB: Function.prototype.call.bind(DataView.prototype.setFloat32),
      bC: (string, times) => string.repeat(times),
      bD: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI16ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      bE: (x0,x1) => x0.getModifierState(x1),
      bF: x0 => x0.height,
      bG: x0 => x0.selectionStart,
      bH: x0 => x0.current(),
      bI: (x0,x1) => x0.readAsArrayBuffer(x1),
      bJ: (x0,x1,x2) => x0.createDataChannel(x1,x2),
      bK: () => globalThis.navigator,
      bL: (x0,x1) => x0.sqlite3_stmt_isexplain(x1),
      bM: (x0,x1,x2,x3) => ({clientVersion: x0,root: x1,synchronizationBuffer: x2,communicationBuffer: x3}),
      bN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2,x3,x4) { return wasmFunction(f,arguments.length,x0,x1,x2,x3,x4) }),
      bO: x0 => x0.terminate(),
      bP: (x0,x1,x2) => ({width: x0,height: x1,facingMode: x2}),
      bQ: (x0,x1) => { x0.onload = x1 },
      bR: (x0,x1) => x0.item(x1),
      c: (o0, o1, o2, o3) => [o0, o1, o2, o3],
      cB: Function.prototype.call.bind(DataView.prototype.getFloat32),
      cC: x0 => x0.dotAll,
      cD: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI32ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      cE: x0 => x0.buttons,
      cF: x0 => x0.width,
      cG: x0 => x0.selectionEnd,
      cH: (x0,x1) => new Intl.v8BreakIterator(x0,x1),
      cI: x0 => x0.result,
      cJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      cK: () => {
        return typeof process != "undefined" &&
               Object.prototype.toString.call(process) == "[object process]" &&
               process.platform == "win32"
      },
      cL: (x0,x1) => x0.dart_sqlite3_free(x1),
      cM: x0 => x0.close(),
      cN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2,x3) { return wasmFunction(f,arguments.length,x0,x1,x2,x3) }),
      cO: (x0,x1) => new SharedWorker(x0,x1),
      cP: (x0,x1) => x0.getUserMedia(x1),
      cQ: (x0,x1) => { x0.src = x1 },
      cR: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      d: (x0,x1,x2) => { x0[x1] = x2 },
      dB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      dC: x0 => x0.unicode,
      dD: (s) => +s,
      dE: x0 => x0.ctrlKey,
      dF: x0 => x0.clientHeight,
      dG: (x0,x1) => { x0.name = x1 },
      dH: x0 => x0.v8BreakIterator,
      dI: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      dJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      dK: () => {
        // On browsers return `globalThis.location.href`
        if (globalThis.location != null) {
          return globalThis.location.href;
        }
        return null;
      },
      dL: (x0,x1,x2,x3,x4,x5,x6) => x0.sqlite3_prepare_v3(x1,x2,x3,x4,x5,x6),
      dM: x0 => x0.getSize(),
      dN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2,x3) { return wasmFunction(f,arguments.length,x0,x1,x2,x3) }),
      dO: x0 => x0.start(),
      dP: (x0,x1) => x0.removeItem(x1),
      dQ: (x0,x1) => { x0.crossOrigin = x1 },
      dR: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      e: o => o,
      eB: Function.prototype.call.bind(DataView.prototype.getUint32),
      eC: x0 => x0.ignoreCase,
      eD: s => {
        if (!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(s)) {
          return NaN;
        }
        return parseFloat(s);
      },
      eE: x0 => x0.getBoundingClientRect(),
      eF: x0 => x0.clientWidth,
      eG: (x0,x1) => { x0.placeholder = x1 },
      eH: () => globalThis.Intl,
      eI: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      eJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      eK: (o, p) => p in o,
      eL: (x0,x1,x2,x3,x4,x5) => x0.sqlite3_exec(x1,x2,x3,x4,x5),
      eM: (x0,x1) => x0.truncate(x1),
      eN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2,x3) { return wasmFunction(f,arguments.length,x0,x1,x2,x3) }),
      eO: x0 => x0.port,
      eP: x0 => x0.localStorage,
      eQ: (x0,x1) => { x0.lang = x1 },
      eR: x0 => globalThis.URL.createObjectURL(x0),
      f: (o, p) => o[p],
      fB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      fC: x0 => x0.multiline,
      fD: s => s.trim(),
      fE: x0 => x0.y,
      fF: x0 => x0.isConnected,
      fG: (x0,x1) => { x0.autocomplete = x1 },
      fH: (x0,x1) => x0.segment(x1),
      fI: (x0,x1,x2,x3) => x0.removeEventListener(x1,x2,x3),
      fJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      fK: x0 => x0.groups,
      fL: (x0,x1) => x0.sqlite3_changes(x1),
      fM: x0 => ({at: x0}),
      fN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2,x3) { return wasmFunction(f,arguments.length,x0,x1,x2,x3) }),
      fO: (x0,x1,x2,x3,x4,x5,x6,x7,x8,x9) => x0.drawImage(x1,x2,x3,x4,x5,x6,x7,x8,x9),
      fP: (x0,x1,x2) => x0.setItem(x1,x2),
      fQ: (x0,x1) => { x0.type = x1 },
      fR: x0 => x0.name,
      g: () => globalThis,
      gB: Function.prototype.call.bind(DataView.prototype.getInt32),
      gC: (string, token) => string.split(token),
      gD: x0 => x0.classList,
      gE: x0 => x0.x,
      gF: x0 => x0.head,
      gG: (x0,x1) => { x0.type = x1 },
      gH: x0 => x0.index,
      gI: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      gJ: (x0,x1) => { x0.onbufferedamountlow = x1 },
      gK: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      gL: (x0,x1) => x0.sqlite3_last_insert_rowid(x1),
      gM: x0 => x0.flush(),
      gN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      gO: (x0,x1) => x0.getContext(x1),
      gP: x0 => x0.deviceId,
      gQ: (x0,x1) => { x0.defer = x1 },
      gR: x0 => x0.size,
      h: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      hB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      hC: o => o instanceof Array,
      hD: x0 => x0.relatedTarget,
      hE: x0 => x0.top,
      hF: (x0,x1) => { x0.content = x1 },
      hG: (x0,x1) => { x0.name = x1 },
      hH: x0 => x0.next(),
      hI: () => new XMLHttpRequest(),
      hJ: (x0,x1) => { x0.onmessage = x1 },
      hK: (x0,x1) => x0.postMessage(x1),
      hL: x0 => globalThis.Number(x0),
      hM: (x0,x1) => x0.write(x1),
      hN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      hO: (x0,x1) => { x0.height = x1 },
      hP: x0 => x0.getCapabilities(),
      hQ: (x0,x1) => { x0.async = x1 },
      hR: x0 => x0.parentNode,
      i: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      iB: o => o instanceof Uint16Array,
      iC: (a, i) => a[i],
      iD: x0 => x0.hasFocus(),
      iE: x0 => x0.left,
      iF: (x0,x1) => { x0.name = x1 },
      iG: (x0,x1) => { x0.placeholder = x1 },
      iH: x0 => x0.value,
      iI: (x0,x1,x2,x3) => x0.open(x1,x2,x3),
      iJ: x0 => x0.arrayBuffer(),
      iK: x0 => x0.close(),
      iL: x0 => globalThis.Number.isSafeInteger(x0),
      iM: (x0,x1,x2) => x0.write(x1,x2),
      iN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2,x3,x4) { return wasmFunction(f,arguments.length,x0,x1,x2,x3,x4) }),
      iO: (x0,x1) => { x0.width = x1 },
      iP: () => ({}),
      iQ: (x0,x1) => { x0.id = x1 },
      iR: x0 => x0.length,
      j: (x0,x1) => ({addView: x0,removeView: x1}),
      jB: Function.prototype.call.bind(DataView.prototype.getUint16),
      jC: a => a.length,
      jD: x0 => x0.shiftKey,
      jE: x0 => x0.scrollTop,
      jF: (x0,x1) => x0.removeChild(x1),
      jG: (x0,x1) => { x0.scrollTop = x1 },
      jH: x0 => x0.done,
      jI: x0 => x0.send(),
      jJ: x0 => x0.data,
      jK: (x0,x1) => ({i: x0,p: x1}),
      jL: (o, a) => o % a,
      jM: x0 => x0.createSyncAccessHandle(),
      jN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      jO: (x0,x1) => x0.transferFromImageBitmap(x1),
      jP: (x0,x1) => x0.applyConstraints(x1),
      jQ: x0 => x0.videoHeight,
      jR: x0 => x0.files,
      k: (l, r) => l === r,
      kB: o => o instanceof Int16Array,
      kC: (x0,x1) => x0.test(x1),
      kD: x0 => x0.body,
      kE: x0 => x0.offsetTop,
      kF: x0 => x0.firstChild,
      kG: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      kH: (o, m, a) => o[m].apply(o, a),
      kI: x0 => x0.type,
      kJ: (x0,x1) => { x0.onopen = x1 },
      kK: () => new Array(),
      kL: (o, a) => o / a,
      kM: x0 => ({create: x0}),
      kN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      kO: x0 => x0.height,
      kP: (x0,x1) => { x0.whiteBalanceMode = x1 },
      kQ: x0 => x0.videoWidth,
      kR: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      l: x0 => x0.random(),
      lB: Function.prototype.call.bind(DataView.prototype.getInt16),
      lC: x0 => x0.userAgent,
      lD: x0 => x0.visibilityState,
      lE: x0 => x0.scrollLeft,
      lF: x0 => x0.viewConstraints,
      lG: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      lH: x0 => x0.iterator,
      lI: x0 => x0.response,
      lJ: (x0,x1) => { x0.onclose = x1 },
      lK: (x0,x1) => ({c: x0,r: x1}),
      lL: (x0,x1,x2) => x0.sqlite3_column_name(x1,x2),
      lM: (x0,x1,x2) => x0.getFileHandle(x1,x2),
      lN: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2) { return wasmFunction(f,arguments.length,x0,x1,x2) }),
      lO: x0 => x0.width,
      lP: x0 => x0.whiteBalanceMode,
      lQ: x0 => x0.stream,
      lR: x0 => x0.target,
      m: o => o,
      mB: o => o instanceof Uint8ClampedArray,
      mC: x0 => x0.navigator,
      mD: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      mE: x0 => x0.offsetLeft,
      mF: x0 => x0.hostElement,
      mG: s => {
        if (/[[\]{}()*+?.\\^$|]/.test(s)) {
            s = s.replace(/[[\]{}()*+?.\\^$|]/g, '\\$&');
        }
        return s;
      },
      mH: () => globalThis.Symbol,
      mI: (x0,x1) => { x0.responseType = x1 },
      mJ: (x0,x1) => { x0.maxPacketLifeTime = x1 },
      mK: (x0,x1) => { x0.onmessage = x1 },
      mL: (x0,x1,x2) => x0.sqlite3_column_blob(x1,x2),
      mM: x0 => ({create: x0}),
      mN: (x0,x1) => x0.getBigInt64(x1),
      mO: x0 => x0.rasterEndMilliseconds,
      mP: (x0,x1) => { x0.exposureMode = x1 },
      mQ: x0 => x0.play(),
      mR: (x0,x1) => { x0.display = x1 },
      n: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'number') return 1;
        return 2;
      },
      nB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      nC: Function.prototype.call.bind(String.prototype.toLowerCase),
      nD: x0 => x0.disconnect(),
      nE: x0 => x0.offsetParent,
      nF: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      nG: x0 => x0.keyCode,
      nH: (x0,x1) => new Intl.Segmenter(x0,x1),
      nI: x0 => x0.vendor,
      nJ: (x0,x1) => { x0.maxRetransmits = x1 },
      nK: (o, a) => o == a,
      nL: (x0,x1,x2) => x0.sqlite3_column_bytes(x1,x2),
      nM: (x0,x1,x2) => x0.getDirectoryHandle(x1,x2),
      nN: (x0,x1) => x0.getInt32(x1),
      nO: x0 => x0.rasterStartMilliseconds,
      nP: x0 => x0.exposureMode,
      nQ: x0 => x0.paused,
      nR: (x0,x1) => { x0.accept = x1 },
      o: () => globalThis.Math,
      oB: Function.prototype.call.bind(DataView.prototype.setInt32),
      oC: Object.is,
      oD: x0 => new Intl.Locale(x0),
      oE: x0 => x0.offsetY,
      oF: x0 => ({runApp: x0}),
      oG: (x0,x1) => x0.scrollIntoView(x1),
      oH: x0 => x0.Segmenter,
      oI: x0 => x0.navigator,
      oJ: (x0,x1) => { x0.binaryType = x1 },
      oK: (o, t) => typeof o === t,
      oL: (x0,x1,x2) => x0.sqlite3_column_text(x1,x2),
      oM: (x0,x1) => new URL(x0,x1),
      oN: (x0,x1) => x0.read(x1),
      oO: x0 => x0.imageBitmaps,
      oP: (x0,x1) => { x0.focusMode = x1 },
      oQ: (x0,x1,x2,x3) => x0.drawImage(x1,x2,x3),
      oR: (x0,x1) => { x0.multiple = x1 },
      p: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      pB: Function.prototype.call.bind(DataView.prototype.setUint32),
      pC: x0 => x0.vendor,
      pD: x0 => x0.region,
      pE: x0 => x0.offsetX,
      pF: Function.prototype.call.bind(DataView.prototype.setBigInt64),
      pG: x0 => x0.multiViewEnabled,
      pH: x0 => x0.buffer,
      pI: () => globalThis.window,
      pJ: x0 => new RTCPeerConnection(x0),
      pK: x0 => x0.r,
      pL: (x0,x1,x2) => x0.sqlite3_column_double(x1,x2),
      pM: x0 => x0.pathname,
      pN: (x0,x1,x2) => x0.read(x1,x2),
      pO: x0 => x0.canvasKitMaximumSurfaces,
      pP: x0 => x0.focusMode,
      pQ: (x0,x1,x2,x3,x4) => x0.getImageData(x1,x2,x3,x4),
      pR: (x0,x1) => { x0.draggable = x1 },
      q: b => !!b,
      qB: Function.prototype.call.bind(DataView.prototype.setInt16),
      qC: (x0,x1) => x0.createTextNode(x1),
      qD: x0 => x0.script,
      qE: (o, p, r) => o.replace(p, () => r),
      qF: (o, start, length) => new BigInt64Array(o.buffer, o.byteOffset + start, length),
      qG: (x0,x1) => x0.replaceWith(x1),
      qH: x0 => x0.wasmMemory,
      qI: x0 => new Blob(x0),
      qJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      qK: x0 => x0.c,
      qL: (x0,x1,x2) => x0.sqlite3_column_int64(x1,x2),
      qM: x0 => x0.getDirectory(),
      qN: () => globalThis.WebAssembly,
      qO: x0 => x0.hostElement,
      qP: x0 => x0.enumerateDevices(),
      qQ: (x0,x1,x2) => x0.readBarcodes(x1,x2),
      qR: (x0,x1) => { x0.type = x1 },
      r: () => globalThis.document,
      rB: Function.prototype.call.bind(DataView.prototype.setUint16),
      rC: (x0,x1) => { x0.id = x1 },
      rD: x0 => x0.language,
      rE: (o, p, r) => o.replaceAll(p, () => r),
      rF: Function.prototype.call.bind(DataView.prototype.getBigInt64),
      rG: (x0,x1) => { x0.className = x1 },
      rH: () => globalThis.window._flutter_skwasmInstance,
      rI: x0 => globalThis.fetch(x0),
      rJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      rK: x0 => x0.p,
      rL: (x0,x1,x2) => x0.sqlite3_column_type(x1,x2),
      rM: () => globalThis.navigator,
      rN: x0 => x0.href,
      rO: x0 => x0.location,
      rP: x0 => x0.deviceId,
      rQ: x0 => x0.text,
      rR: x0 => x0.extraAssets,
      s: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      sB: Function.prototype.call.bind(DataView.prototype.setUint8),
      sC: (x0,x1) => { x0.nonce = x1 },
      sD: x0 => x0.languages,
      sE: x0 => x0.deltaMode,
      sF: o => o.byteLength,
      sG: (x0,x1) => { x0.tabIndex = x1 },
      sH: () => new TextDecoder(),
      sI: x0 => x0.arrayBuffer(),
      sJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      sK: x0 => x0.i,
      sL: (x0,x1) => x0.sqlite3_column_count(x1),
      sM: (x0,x1) => globalThis.fetch(x0,x1),
      sN: (x0,x1) => x0.openCursor(x1),
      sO: (x0,x1) => x0.getModifierState(x1),
      sP: x0 => x0.kind,
      sQ: x0 => x0.format,
      sR: x0 => x0.fontManifest,
      t: (x0,x1) => x0.focus(x1),
      tB: Function.prototype.call.bind(DataView.prototype.setInt8),
      tC: x0 => x0.nonce,
      tD: (x0,x1) => x0.observe(x1),
      tE: x0 => x0.deltaY,
      tF: (x0,x1,x2,x3) => x0.pushState(x1,x2,x3),
      tG: (x0,x1) => { x0.action = x1 },
      tH: (map, o, v) => map.set(o, v),
      tI: x0 => x0.persist(),
      tJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      tK: x0 => x0.port1,
      tL: (x0,x1) => x0.sqlite3_close_v2(x1),
      tM: (x0,x1) => x0.sqlite3session_delete(x1),
      tN: () => globalThis.Blob,
      tO: x0 => x0.metaKey,
      tP: x0 => x0.mediaDevices,
      tQ: x0 => x0.bytes,
      tR: x0 => x0.assetManifest,
      u: () => ({}),
      uB: Function.prototype.call.bind(DataView.prototype.getInt8),
      uC: () => globalThis.window.flutterConfiguration,
      uD: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      uE: x0 => x0.deltaX,
      uF: x0 => x0.history,
      uG: (x0,x1) => { x0.method = x1 },
      uH: (map, o) => map.get(o),
      uI: x0 => x0.storage,
      uJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      uK: (x0,x1,x2) => x0.transaction(x1,x2),
      uL: (x0,x1,x2,x3,x4,x5,x6) => x0.dart_sqlite3_create_function_v2(x1,x2,x3,x4,x5,x6),
      uM: (x0,x1,x2,x3) => x0.register(x1,x2,x3),
      uN: x0 => x0.value,
      uO: x0 => x0.altKey,
      uP: (x0,x1) => x0.getItem(x1),
      uQ: x0 => x0.y,
      uR: x0 => x0.buildConfig,
      v: (o, p, v) => o[p] = v,
      vB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      vC: (x0,x1) => x0.attachShadow(x1),
      vD: x0 => new ResizeObserver(x0),
      vE: x0 => x0.wheelDeltaY,
      vF: x0 => x0.search,
      vG: (x0,x1) => { x0.noValidate = x1 },
      vH: () => new WeakMap(),
      vI: (x0,x1) => x0.send(x1),
      vJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      vK: x0 => x0.close(),
      vL: (x0,x1,x2,x3) => x0.sqlite3_result_error(x1,x2,x3),
      vM: (x0,x1) => x0.unregister(x1),
      vN: x0 => x0.key,
      vO: x0 => x0.ctrlKey,
      vP: x0 => x0.facingMode,
      vQ: x0 => x0.x,
      vR: x0 => x0.length,
      w: () => [],
      wB: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      wC: (x0,x1) => x0.createElement(x1),
      wD: (x0,x1) => x0.getPropertyValue(x1),
      wE: x0 => x0.wheelDeltaX,
      wF: x0 => x0.location,
      wG: x0 => x0.click(),
      wH: (a, i) => a.splice(i, 1),
      wI: (x0,x1) => ({type: x0,sdp: x1}),
      wJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      wK: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      wL: (x0,x1,x2) => x0.sqlite3_result_subtype(x1,x2),
      wM: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      wN: x0 => x0.continue(),
      wO: x0 => x0.isComposing,
      wP: x0 => x0.mediaDevices,
      wQ: x0 => x0.bottomLeft,
      wR: x0 => x0.getReader(),
      x: (a, i) => a.push(i),
      xB: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      xC: x0 => x0.scale,
      xD: x0 => globalThis.parseFloat(x0),
      xE: x0 => x0.bottom,
      xF: x0 => x0.pathname,
      xG: (x0,x1) => x0.getElementsByClassName(x1),
      xH: a => a.pop(),
      xI: (x0,x1) => x0.setRemoteDescription(x1),
      xJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      xK: x0 => x0.commit(),
      xL: (x0,x1,x2,x3,x4) => x0.sqlite3_result_blob64(x1,x2,x3,x4),
      xM: x0 => new FinalizationRegistry(x0),
      xN: x0 => x0.error,
      xO: x0 => x0.code,
      xP: () => globalThis.BarcodeDetector.getSupportedFormats(),
      xQ: x0 => x0.bottomRight,
      xR: x0 => x0.value,
      y: x0 => new Int8Array(x0),
      yB: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      yC: x0 => x0.visualViewport,
      yD: (x0,x1) => x0.getComputedStyle(x1),
      yE: x0 => x0.right,
      yF: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      yG: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmF32ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      yH: x0 => x0.debugSkipFontRetryDelay,
      yI: (x0,x1,x2) => x0.addEventListener(x1,x2),
      yJ: x0 => x0.connectionState,
      yK: x0 => x0.abort(),
      yL: (x0,x1,x2,x3,x4) => x0.sqlite3_result_text(x1,x2,x3,x4),
      yM: () => globalThis.FinalizationRegistry,
      yN: x0 => x0.result,
      yO: x0 => x0.repeat,
      yP: x0 => x0.reset,
      yQ: x0 => x0.topRight,
      yR: x0 => x0.done,
      z: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI8ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      zB: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      zC: x0 => x0.devicePixelRatio,
      zD: x0 => x0.documentElement,
      zE: x0 => x0.clientY,
      zF: o => {
        const proto = Object.getPrototypeOf(o);
        return proto === Object.prototype || proto === null;
      },
      zG: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmF64ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      zH: (x0,x1,x2) => x0.set(x1,x2),
      zI: x0 => x0.getSelectedCandidatePair(),
      zJ: x0 => x0.userAgent,
      zK: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      zL: (x0,x1,x2) => x0.sqlite3_result_double(x1,x2),
      zM: x0 => x0.exports,
      zN: (x0,x1) => globalThis.IDBKeyRange.bound(x0,x1),
      zO: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      zP: x0 => x0.stopContinuousDecode,
      zQ: x0 => x0.topLeft,
      zR: x0 => x0.read(),

    };

    const baseImports = {
      _: dart2wasm,
      Math: Math,
      Date: Date,
      Object: Object,
      Array: Array,
      Reflect: Reflect,
      WebAssembly: {
        JSTag: WebAssembly.JSTag,
      },
      "": new Proxy({}, { get(_, prop) { return prop; } }),

    };

    

    dartInstance = await WebAssembly.instantiate(this.module, {
      ...baseImports,
      ...additionalImports,
      
    });

    return new InstantiatedApp(this, dartInstance);
  }
}

class InstantiatedApp {
  constructor(compiledApp, instantiatedModule) {
    this.compiledApp = compiledApp;
    this.instantiatedModule = instantiatedModule;
  }

  // Call the main function with the given arguments.
  invokeMain(...args) {
    this.instantiatedModule.exports.$invokeMain(args);
  }
}
