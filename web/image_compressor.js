// ============================================================
// 🗜️ Image Compressor Module
// ============================================================
// ماژول مستقل کم‌کردن حجم عکس با Canvas.
// نکته: کتابخانه‌ی QR (zxing) در qr_decoder.js بارگذاری می‌شود؛
// این فایل عمدتاً مستقل است تا بار اضافی روی صفحه ایجاد نکند.

// ---------- Utility: Format bytes ----------
window.formatBytes = function (bytes) {
  if (bytes === 0) return "0 B";
  const k = 1024;
  const sizes = ["B", "KB", "MB", "GB"];
  const i = Math.floor(Math.log(bytes) / Math.log(k));
  return (bytes / Math.pow(k, i)).toFixed(2) + " " + sizes[i];
};

function formatBytes(bytes) {
  return window.formatBytes(bytes);
}

// ---------- Utility: Load image from File ----------
function loadImageFromFile(file) {
  return new Promise((resolve, reject) => {
    const img = new Image();
    const url = URL.createObjectURL(file);
    img.onload = () => {
      URL.revokeObjectURL(url);
      resolve(img);
    };
    img.onerror = () => {
      URL.revokeObjectURL(url);
      reject("Cannot load image");
    };
    img.src = url;
  });
}

// ---------- Utility: Compress image via Canvas ----------
function compressImage(img, options) {
  const { quality = 0.8, format = "image/jpeg" } = options;
  const w = img.naturalWidth;
  const h = img.naturalHeight;

  const canvas = document.createElement("canvas");
  canvas.width = w;
  canvas.height = h;
  const ctx = canvas.getContext("2d");

  // پس‌زمینه‌ی سفید برای JPEG (شفافیت PNG را ندارد)
  if (format === "image/jpeg") {
    ctx.fillStyle = "#FFFFFF";
    ctx.fillRect(0, 0, w, h);
  }

  ctx.drawImage(img, 0, 0, w, h);

  return new Promise((resolve) => {
    canvas.toBlob(
      (blob) => resolve({ blob, width: w, height: h, canvas }),
      format,
      quality
    );
  });
}

// ---------- آمادگی ماژول ----------
window.testImageCompressor = function () {
  return "Compressor is ready";
};

// ============================================================
// Image Compressor API
// ============================================================

/**
 * کم‌کردن حجم عکس با گزارش پیشرفت
 *
 * @param {File} file
 * @param {Object} options - { quality, format }
 * @param {Function} onProgress - (percent, stageText) => void
 * @returns {Promise<Object>}
 */
window.compressImageFile = async function (
  file,
  options = {},
  onProgress = () => {}
) {
  const {
    quality = 0.8,
    format = "image/jpeg",
  } = options;

  if (!(file instanceof File) && !(file instanceof Blob)) {
    throw new Error("Invalid file");
  }

  const originalSize = file.size;

  onProgress(5, "در حال بارگذاری عکس...");
  const img = await loadImageFromFile(file);

  onProgress(40, "در حال فشرده‌سازی با حفظ ابعاد اصلی...");
  const { blob, width, height, canvas } = await compressImage(img, {
    quality,
    format,
  });

  onProgress(90, "در حال نهایی‌سازی...");

  const compressedSize = blob.size;
  const savedPercent =
    originalSize > 0 ? ((1 - compressedSize / originalSize) * 100).toFixed(1) : 0;

  const dataUrl = canvas.toDataURL(format, quality);
  const previewUrl = URL.createObjectURL(blob);

  const ext =
    format === "image/jpeg" ? "jpg" : format === "image/png" ? "png" : "webp";
  const baseName = file.name.replace(/\.[^/.]+$/, "");
  const outputName = `${baseName}_compressed.${ext}`;

  onProgress(100, "تکمیل شد!");

  return {
    blob,
    previewUrl,
    dataUrl,
    outputName,
    originalSize,
    compressedSize,
    originalSizeText: formatBytes(originalSize),
    compressedSizeText: formatBytes(compressedSize),
    savedPercent: parseFloat(savedPercent),
    width,
    height,
    originalWidth: img.naturalWidth,
    originalHeight: img.naturalHeight,
    format,
    quality,
  };
};

/**
 * دانلود Blob در مرورگر
 */
window.downloadBlob = function (blob, filename) {
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
  setTimeout(() => URL.revokeObjectURL(url), 1000);
};

// ============================================================
// 📦 ZIP Builder (بدون کتابخانهٔ خارجی — ساختار استاندارد ZIP)
// ============================================================
// یک ZIP با فشرده‌سازی STORE (بدون فشرده‌سازی) می‌سازد. چون خودِ
// عکس‌های خروجی از قبل فشرده‌اند، این روش هم سریع است و هم تفاوتی
// در حجم نهایی ایجاد نمی‌کند. CRC32 برای هر فایل محاسبه می‌شود تا
// فایل خروجی توسط همهٔ ابزارها معتبر شناخته شود.

(function () {
  // جدول CRC32
  const crcTable = (() => {
    const table = new Uint32Array(256);
    for (let n = 0; n < 256; n++) {
      let c = n;
      for (let k = 0; k < 8; k++) {
        c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
      }
      table[n] = c >>> 0;
    }
    return table;
  })();

  function crc32(bytes) {
    let crc = 0xffffffff;
    for (let i = 0; i < bytes.length; i++) {
      crc = (crc >>> 8) ^ crcTable[(crc ^ bytes[i]) & 0xff];
    }
    return (crc ^ 0xffffffff) >>> 0;
  }

  // تبدیل رشته به UTF-8 bytes
  function strToBytes(str) {
    return new TextEncoder().encode(str);
  }

  // نوشتن uint32 little-endian
  function u32(bytes, offset, value) {
    bytes[offset] = value & 0xff;
    bytes[offset + 1] = (value >>> 8) & 0xff;
    bytes[offset + 2] = (value >>> 16) & 0xff;
    bytes[offset + 3] = (value >>> 24) & 0xff;
  }

  // نوشتن uint16 little-endian
  function u16(bytes, offset, value) {
    bytes[offset] = value & 0xff;
    bytes[offset + 1] = (value >>> 8) & 0xff;
  }

  /**
   * ساخت ZIP از لیستی از فایل‌ها.
   *
   * @param {Array<{name: string, data: Uint8Array|ArrayBuffer|string}>} files
   *        data می‌تواند بایت‌های خام یا یک data URL (base64) باشد.
   * @returns {Blob} فایل ZIP
   */
  window.buildZip = function (files) {
    if (!Array.isArray(files) || files.length === 0) {
      throw new Error("ZIP requires at least one file");
    }

    const chunks = [];
    const centralDirectory = [];
    let offset = 0;

    for (const file of files) {
      if (!file || typeof file.name !== "string" || file.data == null) {
        throw new Error("Invalid ZIP file entry");
      }

      const nameBytes = strToBytes(file.name);
      let data = file.data;
      // پشتیبانی از data URL (base64)
      if (typeof data === "string" && data.startsWith("data:")) {
        const base64 = data.split(",")[1] || "";
        const binary = atob(base64);
        const tmp = new Uint8Array(binary.length);
        for (let i = 0; i < binary.length; i++) {
          tmp[i] = binary.charCodeAt(i);
        }
        data = tmp;
      }
      if (!(data instanceof Uint8Array)) {
        data = new Uint8Array(data);
      }
      if (data.length === 0) {
        throw new Error(`ZIP entry is empty: ${file.name}`);
      }
      const crc = crc32(data);
      const size = data.length;

      // ---------- Local File Header (30 bytes + name) ----------
      const localHeader = new Uint8Array(30 + nameBytes.length);
      u32(localHeader, 0, 0x04034b50); // signature
      u16(localHeader, 4, 20); // version needed
      u16(localHeader, 6, 0); // flags
      u16(localHeader, 8, 0); // method: STORE
      u16(localHeader, 10, 0); // time
      u16(localHeader, 12, 0); // date
      u32(localHeader, 14, crc); // crc32
      u32(localHeader, 18, size); // compressed size
      u32(localHeader, 22, size); // uncompressed size
      u16(localHeader, 26, nameBytes.length); // name length
      u16(localHeader, 28, 0); // extra length
      localHeader.set(nameBytes, 30);

      chunks.push(localHeader, data);

      // ---------- Central Directory Header ----------
      const centralHeader = new Uint8Array(46 + nameBytes.length);
      u32(centralHeader, 0, 0x02014b50); // signature
      u16(centralHeader, 4, 20); // version made by
      u16(centralHeader, 6, 20); // version needed
      u16(centralHeader, 8, 0); // flags
      u16(centralHeader, 10, 0); // method: STORE
      u16(centralHeader, 12, 0); // time
      u16(centralHeader, 14, 0); // date
      u32(centralHeader, 16, crc); // crc32
      u32(centralHeader, 20, size); // compressed size
      u32(centralHeader, 24, size); // uncompressed size
      u16(centralHeader, 28, nameBytes.length); // name length
      u16(centralHeader, 30, 0); // extra length
      u16(centralHeader, 32, 0); // comment length
      u16(centralHeader, 34, 0); // disk number
      u16(centralHeader, 36, 0); // internal attrs
      u32(centralHeader, 38, 0); // external attrs
      u32(centralHeader, 42, offset); // offset of local header
      centralHeader.set(nameBytes, 46);

      centralDirectory.push(centralHeader);
      offset += localHeader.length + data.length;
    }

    // ---------- End Of Central Directory ----------
    const eocd = new Uint8Array(22);
    u32(eocd, 0, 0x06054b50); // signature
    u16(eocd, 4, 0); // disk number
    u16(eocd, 6, 0); // disk with CD
    u16(eocd, 8, files.length); // entries on this disk
    u16(eocd, 10, files.length); // total entries
    u32(eocd, 12, centralDirectory.reduce((s, c) => s + c.length, 0)); // CD size
    u32(eocd, 16, offset); // CD offset
    u16(eocd, 20, 0); // comment length

    return new Blob([...chunks, ...centralDirectory, eocd], {
      type: "application/zip",
    });
  };

  console.log("📦 ZIP Builder loaded");
})();

console.log("✅ Image Compressor loaded");
