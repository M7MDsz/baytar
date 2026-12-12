// Baytar showcase page: language, the "try as" buttons, the phone frame and the APK link.
(function () {
  'use strict';

  var TEXT = {
    ar: {
      brand: 'بيطار',
      title: 'استشارات بيطرية عن بُعد',
      lead: 'يصف مالك الحيوان الحالة بالكتابة أو الصوت أو الصور، ويحجز طبيباً بيطرياً مرخّصاً ويقابله بالفيديو. ' +
        'الطبيب يراجع الحالة ويوثّق النتيجة، والمشرف يتحقق من التراخيص.',
      how1: 'اختر دوراً لتفتح التطبيق وقد سجّلت الدخول به.',
      how2: 'أو سجّل الدخول بنفسك بالحسابات أدناه. يشاركها كل الزوار، فقد تجد بياناتها تغيّرت.',
      owner: 'جرّب كمالك حيوان',
      vet: 'جرّب كطبيب بيطري',
      admin: 'جرّب كمشرف',
      password: 'كلمة المرور للحسابات الثلاثة:',
      copy: 'نسخ',
      copied: 'نُسخت',
      plain: 'افتح التطبيق دون تسجيل الدخول',
      apkTitle: 'تطبيق أندرويد',
      apkMeta: '{size} ميجابايت · أندرويد 7 أو أحدث',
      apkMetaNoSize: 'أندرويد 7 أو أحدث',
      apkNote: 'يطلب الهاتف أول مرة السماح بالتثبيت من هذا المصدر.',
      apkButton: 'تنزيل APK',
      foot: 'مشروع فريق في مقرر SWE 444، جامعة الملك سعود',
      code: 'الكود على GitHub',
      toggle: 'English',
      frame: 'تطبيق بيطار',
      description: 'بيطار: استشارات بيطرية عن بُعد. جرّب التطبيق كمالك حيوان أو طبيب بيطري أو مشرف.'
    },
    en: {
      brand: 'Baytar',
      title: 'Virtual vet consultations',
      lead: "Owners describe their animal's problem in text, voice or photos, book a licensed vet and meet them " +
        'by video. Vets review the case and record the outcome. Admins verify licences.',
      how1: 'Pick a role to open the app already signed in.',
      how2: 'Or sign in yourself with the accounts below. Every visitor shares them, so their data may have changed.',
      owner: 'Try as owner',
      vet: 'Try as vet',
      admin: 'Try as admin',
      password: 'Password for all three:',
      copy: 'Copy',
      copied: 'Copied',
      plain: 'Open the app without signing in',
      apkTitle: 'Android app',
      apkMeta: '{size} MB · Android 7 or later',
      apkMetaNoSize: 'Android 7 or later',
      apkNote: 'The first time, your phone asks you to allow installs from this source.',
      apkButton: 'Download APK',
      foot: 'SWE 444 team project, King Saud University',
      code: 'Code on GitHub',
      toggle: 'العربية',
      frame: 'Baytar app',
      description: 'Baytar: virtual vet consultations. Try the app as an animal owner, a vet or an admin.'
    }
  };

  function readJson(id) {
    try { return JSON.parse(document.getElementById(id).textContent); } catch (e) { return null; }
  }

  var demo = readJson('demo-accounts');
  var config = readJson('site-config') || {};
  var framed = window.matchMedia('(min-width: 501px)'); // 500 px or less: no frame, the app opens full screen
  var beside = window.matchMedia('(min-width: 900px)'); // the phone beside the text, not under it
  var frame = document.querySelector('[data-frame]');
  var phone = document.querySelector('[data-phone]');
  var lang = pickLanguage();
  var role = null;

  function pickLanguage() {
    var asked = new URLSearchParams(location.search).get('lang');
    if (asked === 'ar' || asked === 'en') return asked;
    try {
      var saved = localStorage.getItem('baytar.site.lang');
      if (saved === 'ar' || saved === 'en') return saved;
    } catch (e) { /* storage blocked: Arabic */ }
    return 'ar';
  }

  function appUrl(r) {
    return '/app/?lang=' + lang + (r ? '&demo=' + r + '#/' : '#/sign-in');
  }

  function render() {
    var t = TEXT[lang];
    var root = document.documentElement;
    root.lang = lang;
    root.dir = lang === 'ar' ? 'rtl' : 'ltr';
    document.title = lang === 'ar' ? 'بيطار · Baytar' : 'Baytar · بيطار';
    document.querySelector('meta[name="description"]').setAttribute('content', t.description);
    document.querySelectorAll('[data-t]').forEach(function (el) { el.textContent = t[el.getAttribute('data-t')]; });

    var toggle = document.querySelector('[data-lang-toggle]');
    var other = lang === 'ar' ? 'en' : 'ar';
    toggle.textContent = t.toggle;
    toggle.lang = other;
    toggle.href = '?lang=' + other;

    var accounts = demo && demo[lang];
    document.querySelectorAll('.role').forEach(function (a) {
      var r = a.getAttribute('data-role');
      a.href = appUrl(r);
      a.setAttribute('aria-current', String(framed.matches && r === role));
      var email = a.querySelector('[data-email]');
      email.textContent = accounts && accounts[r] ? accounts[r] : '';
    });
    var passwordRow = document.querySelector('[data-password-row]');
    passwordRow.hidden = !(demo && demo.password);
    document.querySelector('[data-password]').textContent = demo && demo.password ? demo.password : '';
    document.querySelector('[data-plain-open]').href = appUrl(null);

    var apk = document.querySelector('[data-apk]');
    apk.hidden = !config.apkUrl;
    if (config.apkUrl) {
      document.querySelector('[data-apk-link]').href = config.apkUrl;
      document.querySelector('[data-apk-meta]').textContent = config.apkSizeMb
        ? t.apkMeta.replace('{size}', config.apkSizeMb) : t.apkMetaNoSize;
    }
    frame.title = t.frame;
  }

  function load(r) {
    role = r;
    if (framed.matches) frame.src = appUrl(r);
    render();
    if (r && framed.matches && !beside.matches) phone.scrollIntoView({ block: 'center', behavior: 'smooth' });
  }

  // The Sarj demo rule: max(0.5, min(2, (100vw - 32px) / 419, (100dvh - 24px) / 878)), so the phone fills the window
  // height with 12 px of air above and below, up to twice its size. Beside the text, the text's width comes off first.
  // CSS zoom rather than a transform, so the app is drawn at the phone's real size and stays sharp.
  function fit() {
    var panel = document.querySelector('.panel');
    if (!framed.matches) { phone.style.zoom = ''; return; }
    var byHeight = (window.innerHeight - 24) / 878;
    // On tall windows the text grows with the phone (up to 1.35x), but only where the width leaves the phone its size.
    var textScale = 1;
    if (beside.matches) {
      var phoneWidth = 419 * Math.min(2, byHeight);
      textScale = Math.max(1, Math.min(1.35, byHeight * 0.92, (window.innerWidth - 56 - 64 - phoneWidth) / 470));
    }
    // site.css zooms the text and widens its column by --text-scale, so its lines break as at 1x.
    document.querySelector('.stage').style.setProperty('--text-scale', textScale.toFixed(4));
    var room = window.innerWidth - 32;
    if (beside.matches) room = window.innerWidth - panel.getBoundingClientRect().width - 56 - 64;
    var scale = Math.max(0.5, Math.min(2, room / 419, byHeight));
    phone.style.zoom = scale.toFixed(4);
  }

  document.querySelectorAll('.role').forEach(function (a) {
    a.addEventListener('click', function (e) {
      if (!framed.matches) return; // phones: follow the link and open the app full screen
      e.preventDefault();
      load(a.getAttribute('data-role'));
    });
  });

  document.querySelector('[data-lang-toggle]').addEventListener('click', function (e) {
    e.preventDefault();
    lang = lang === 'ar' ? 'en' : 'ar';
    try { localStorage.setItem('baytar.site.lang', lang); } catch (err) { /* ignore */ }
    var url = new URL(location.href);
    url.searchParams.set('lang', lang);
    history.replaceState(null, '', url);
    load(role);
    fit();
  });

  document.querySelector('[data-copy]').addEventListener('click', function (e) {
    var button = e.currentTarget;
    if (!navigator.clipboard || !demo) return;
    navigator.clipboard.writeText(demo.password).then(function () {
      button.textContent = TEXT[lang].copied;
      setTimeout(function () { button.textContent = TEXT[lang].copy; }, 1500);
    });
  });

  framed.addEventListener('change', function () {
    if (framed.matches && !frame.getAttribute('src')) frame.src = appUrl(role);
    render();
    fit();
  });
  window.addEventListener('resize', fit);

  render();
  if (framed.matches) frame.src = appUrl(null);
  fit();
})();
