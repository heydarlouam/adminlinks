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
  const {
    maxWidth = img.naturalWidth,
    maxHeight = img.naturalHeight,
    quality = 0.8,
    format = "image/jpeg",
  } = options;

  let { naturalWidth: w, naturalHeight: h } = img;
  if (w > maxWidth || h > maxHeight) {
    const ratio = Math.min(maxWidth / w, maxHeight / h);
    w = Math.round(w * ratio);
    h = Math.round(h * ratio);
  }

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
 * @param {Object} options - { maxWidth, maxHeight, quality, format }
 * @param {Function} onProgress - (percent, stageText) => void
 * @returns {Promise<Object>}
 */
window.compressImageFile = async function (
  file,
  options = {},
  onProgress = () => {}
) {
  const {
    maxWidth = 1920,
    maxHeight = 1920,
    quality = 0.8,
    format = "image/jpeg",
  } = options;

  if (!(file instanceof File) && !(file instanceof Blob)) {
    throw new Error("Invalid file");
  }

  const originalSize = file.size;

  onProgress(5, "در حال بارگذاری عکس...");
  const img = await loadImageFromFile(file);

  onProgress(40, "در حال تغییر اندازه و فشرده‌سازی...");
  const { blob, width, height, canvas } = await compressImage(img, {
    maxWidth,
    maxHeight,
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

console.log("✅ Image Compressor loaded");
