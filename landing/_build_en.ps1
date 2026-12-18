$src = Get-Content 'D:\s_pro\mero_focus\landing\index.html' -Raw -Encoding utf8
$out = $src
$out = $out.Replace('<html lang="ar" dir="rtl">', '<html lang="en" dir="ltr">')
$out = $out.Replace('<title>ميرو فوكس | خطّط يومك وابدأ التركيز</title>', '<title>Mero Focus | Plan your day and start focusing</title>')
$out = $out.Replace('<meta name="description" content="مؤقت بومودورو ومخطط مهام وتقارير في تطبيق واحد يعمل دون إنترنت، مع إشعارات ونافذة عائمة وودجتات للشاشة الرئيسية.">', '<meta name="description" content="A Pomodoro timer, task planner and clear analytics in one offline first app, with notifications, a floating chip and home screen widgets.">')
$out = $out.Replace('<meta property="og:title" content="ميرو فوكس | خطّط يومك وابدأ التركيز">', '<meta property="og:title" content="Mero Focus | Plan your day and start focusing">')
$out = $out.Replace('<meta property="og:description" content="تركيز هادئ ويوم تعرف أين ذهب وقته.">', '<meta property="og:description" content="A calm session every time and a day you can account for.">')
$out = $out.Replace('href="favicon.svg"', 'href="../favicon.svg"')
$out = $out.Replace('<link rel="alternate" hreflang="en" href="en/index.html">', '<link rel="alternate" hreflang="en" href="index.html">')
$out = $out.Replace('<link rel="alternate" hreflang="ar" href="index.html">', '<link rel="alternate" hreflang="ar" href="../index.html">')
$out = $out.Replace('href="styles.css"', 'href="../styles.css"')
$out = $out.Replace('src="i18n.js"', 'src="../i18n.js"').Replace('src="app.js"', 'src="../app.js"')
$out = $out.Replace('<a class="brand" href="index.html"', '<a class="brand" href="../index.html"')
$out = $out.Replace('<a href="en/index.html" lang="en" hreflang="en">EN</a>', '<a href="index.html" lang="en" hreflang="en">EN</a>')
$out = $out.Replace('<a href="index.html" lang="ar" hreflang="ar">العربية</a>', '<a href="../index.html" lang="ar" hreflang="ar">العربية</a>')
$out = $out.Replace('src="assets/', 'src="../assets/')
$out = $out.Replace('content="assets/', 'content="../assets/')

$alts = @(
  @('شاشة المؤقت في تطبيق ميرو فوكس أثناء جلسة تركيز مرتبطة بمهمة', 'The focus timer in Mero Focus during a session linked to a task'),
  @('شاشة جلسة التركيز', 'The focus session screen'),
  @('شاشة مهام اليوم', 'Tasks for today screen'),
  @('شاشة التذكيرات', 'The reminders screen'),
  @('نظرة عامة على التقارير', 'Reports overview'),
  @('تحليل أوقات التركيز في التقارير', 'Focus time analysis in reports'),
  @('إشعار الجلسة على شاشة الهاتف', 'The session notification on the phone'),
  @('النافذة العائمة فوق شاشة الهاتف', 'The floating chip above the phone screen'),
  @('ودجتات التطبيق على الشاشة الرئيسية', 'The app widgets on the home screen')
)
foreach ($pair in $alts) {
  $out = $out.Replace('alt="' + $pair[0] + '"', 'alt="' + $pair[1] + '"')
}

$out = $out.Replace('aria-hidden="true">١</span>', 'aria-hidden="true">1</span>')
$out = $out.Replace('aria-hidden="true">٢</span>', 'aria-hidden="true">2</span>')
$out = $out.Replace('aria-hidden="true">٣</span>', 'aria-hidden="true">3</span>')

[IO.File]::WriteAllText('D:\s_pro\mero_focus\landing\en\index.html', $out, [Text.UTF8Encoding]::new($false))
Write-Output 'wrote en/index.html'
