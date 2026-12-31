(async () => {
  const info = document.getElementById('release-info');
  try {
    const response = await fetch('./release.json', { cache: 'no-cache' });
    if (!response.ok) throw new Error('Release metadata unavailable');
    const release = await response.json();
    document.getElementById('web-link').href = release.webUrl;
    if (release.apkUrl) {
      const apk = document.getElementById('apk-link');
      apk.href = release.apkUrl;
      apk.removeAttribute('aria-disabled');
      const size = new Intl.NumberFormat('fa-IR', { maximumFractionDigits: 1 })
        .format(release.apkBytes / (1024 * 1024));
      info.textContent = 'نسخهٔ ' + release.version + ' · حجم ' + size +
        ' مگابایت · اندروید ۷ به بالا';
    }
  } catch {
    info.textContent = 'اطلاعات نسخه در دسترس نیست.';
  }
})();
