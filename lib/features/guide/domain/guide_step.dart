/// One picture of the guide with what to do on that screen.
class GuideStep {
  const GuideStep({required this.image, required this.title, required this.tips});

  /// File name in `assets/images/guide/`: a simulator screenshot, 540 px wide,
  /// to be taken again when that screen changes.
  final String image;
  final String title;
  final List<String> tips;

  String get asset => 'assets/images/guide/$image.jpg';

  static const all = [
    GuideStep(image: 'home', title: 'ابدأ القراءة', tips: [
      'البطاقة الخضراء تعيدك إلى آخر موضع توقفت عنده.',
      '«ابدأ ختمة» تقسّم المصحف إلى ورد لكل يوم.',
      'الزر المجاور لـ«الأجزاء» ينقلك إلى أي صفحة أو جزء.',
    ]),
    GuideStep(image: 'mushaf', title: 'اقرأ بالطريقة التي تناسبك', tips: [
      'زر «مصحف» و«آيات» ينقلك بين صفحات المصحف وعرض الآيات واحدة واحدة.',
      '«أ+» لتكبير الخط، ومن النقاط الثلاث «⋮» تغيّر شكل الصفحة.',
      'ومنها «اختبر حفظك»: تُخفى الآيات ثم تظهر كلمةً كلمة.',
      'اضغط على اسم السورة للانتقال إلى صفحة أخرى.',
    ]),
    GuideStep(image: 'ayah', title: 'اضغط على أي آية', tips: [
      'ستجد التفسير والاستماع وحفظ الآية كعلامة.',
      'انسخها، أو شاركها مكتوبة أو كصورة.',
      'ولترجمة المعاني، اختر اللغة من الإعدادات.',
    ]),
    GuideStep(image: 'listen', title: 'استمع إلى القرآن', tips: [
      'رمز السماعة يشغّل السورة من موضعك.',
      'من شريط التشغيل غيّر القارئ، وكرّر الآية أو السورة.',
      'حمّل التلاوات من الإعدادات واستمع إليها دون إنترنت.',
    ]),
    GuideStep(image: 'prayer', title: 'مواقيت الصلاة وأدواتها', tips: [
      'حدّد موقعك مرة واحدة لحساب المواقيت والقبلة.',
      'من بطاقة «الأذان» اختر الصوت والتنبيه.',
      'ومن «الصيام والقضاء» سجّل أيامك واعرف ما عليك من قضاء.',
    ]),
    GuideStep(image: 'azkar', title: 'الأذكار', tips: [
      'أذكار الصباح والمساء والصلاة والنوم وغيرها.',
      'اضغط على الذكر كلما قلته، والعدّاد يحسب لك.',
    ]),
    GuideStep(image: 'sebha', title: 'السبحة', tips: [
      'اختر الذكر، واضغط على الدائرة مع كل تسبيحة.',
      'يحفظ التطبيق عدد اليوم والإجمالي.',
    ]),
    GuideStep(image: 'reminders', title: 'دع وارِف يذكّرك', tips: [
      'من صفحة الختمة فعّل تنبيهًا يصلك إن لم تُكمل وردك.',
      'من الإعدادات فعّل تذكير الورد والأذكار وسورة الكهف.',
      'وفي «تنبيهات الصيام ورمضان» الاثنين والخميس والسحور والتراويح.',
    ]),
  ];
}
