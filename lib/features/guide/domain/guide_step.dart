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
      'الكارت الأخضر يرجّعك لآخر مكان وقفت عنده.',
      '«ابدأ ختمة» تقسم المصحف ورد لكل يوم.',
      'الزرار اللي جنب «الأجزاء» يوديك لأي صفحة أو جزء.',
    ]),
    GuideStep(image: 'mushaf', title: 'اقرا بالطريقة اللي تريحك', tips: [
      'زرار «مصحف» و«آيات» يبدّل بين صفحات المصحف وآية آية.',
      '«أ+» تكبّر الخط، ومن النقط التلاتة «⋮» تغيّر شكل الصفحة.',
      'ومنها «سمّع من حفظك»: الآيات تتخفي وتظهر كلمة كلمة.',
      'اضغط على اسم السورة عشان تنتقل لصفحة تانية.',
    ]),
    GuideStep(image: 'ayah', title: 'اضغط على أي آية', tips: [
      'هتلاقي التفسير والاستماع والحفظ كعلامة.',
      'انسخها، أو شاركها مكتوبة أو كصورة.',
      'ولو عايز ترجمة المعاني، اختار اللغة من الإعدادات.',
    ]),
    GuideStep(image: 'listen', title: 'استمع للقرآن', tips: [
      'علامة السماعة تشغّل السورة من مكانك.',
      'من شريط التشغيل غيّر القارئ وكرّر الآية أو السورة.',
      'حمّل التلاوات من الإعدادات واسمعها من غير إنترنت.',
    ]),
    GuideStep(image: 'prayer', title: 'مواقيت الصلاة وأدواتها', tips: [
      'حدد موقعك مرة واحدة عشان المواقيت والقبلة.',
      'من كارت «الأذان» اختار الصوت والتنبيه.',
      'ومن «الصيام والقضاء» علّم أيامك واعرف عليك كام يوم.',
    ]),
    GuideStep(image: 'azkar', title: 'الأذكار', tips: [
      'أذكار الصباح والمساء والصلاة والنوم وغيرها.',
      'اضغط على الذكر كل ما تقوله والعدّاد يحسبلك.',
    ]),
    GuideStep(image: 'sebha', title: 'السبحة', tips: [
      'اختار الذكر، واضغط على الدايرة مع كل تسبيحة.',
      'التطبيق بيحفظ عدد النهارده والإجمالي.',
    ]),
    GuideStep(image: 'reminders', title: 'خلّي وارِف يفكّرك', tips: [
      'من صفحة الختمة شغّل تنبيه ييجي لو الورد لسه ناقص بس.',
      'من الإعدادات شغّل تذكير الورد والأذكار وسورة الكهف.',
      'وفي «تنبيهات الصيام ورمضان» الاتنين والخميس والسحور والتراويح.',
    ]),
  ];
}
