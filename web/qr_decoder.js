import { BrowserQRCodeReader } from "https://cdn.jsdelivr.net/npm/@zxing/browser@0.1.5/+esm";

const reader = new BrowserQRCodeReader();

// تابع تست
window.testQrDecoder = function() {
  console.log('✅ QR Decoder loaded successfully!');
  return 'Decoder is ready';
};

window.decodeQrFromFile = function (file) {
  return new Promise(async (resolve, reject) => {
    try {
      console.log('🔍 Starting QR decode...');

      const image = document.createElement("img");

      image.onload = async () => {
        try {
          console.log('📸 Image loaded, decoding...');
          const result = await reader.decodeFromImageElement(image);
          URL.revokeObjectURL(image.src);

          if (result && result.text) {
            console.log('✅ QR Code found:', result.text);
            resolve(result.text);
          } else {
            console.log('❌ QR Code not found');
            reject("QR Code not found");
          }
        } catch (e) {
          console.log('❌ Decode error:', e);
          reject(e.toString());
        }
      };

      image.onerror = () => {
        console.log('❌ Image load error');
        reject("Cannot load image");
      };

      console.log('📄 Creating object URL...');
      image.src = URL.createObjectURL(file);
      console.log('✅ Object URL created:', image.src);

    } catch (e) {
      console.log('❌ Error:', e);
      reject(e.toString());
    }
  });
};