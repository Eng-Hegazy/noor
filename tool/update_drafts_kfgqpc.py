import re

path = 'c:/noor3/noor-flutter-scaffold-fixed/noor/docs/audit/NOOR_CONTENT_AND_LICENSE_REGISTER.md'
with open(path, 'r', encoding='utf-8') as f:
    text = f.read()

arabic_old = """الموضوع: طلب تصريح مؤسسي لبث وتخزين تسجيلات المصحف المرتل في تطبيق "نور" (NOOR)



إلى: الأمانة العامة لمجمع الملك فهد لطباعة المصحف الشريف

وزارة الشؤون الإسلامية والدعوة والإرشاد

المملكة العربية السعودية

البريد الإلكتروني: info@qurancomplex.gov.sa



السلام عليكم ورحمة الله وبركاته، أما بعد:



يطيب لنا أن نرفع إلى مقامكم الكريم وافر التقدير والامتنان لجهود مجمع الملك فهد المباركة والرائدة في خدمة كتاب الله تعالى ونشره في أرجاء المعمورة بأعلى معايير الإتقان والدقة.



نود أن نعرض على كريم عنايتكم تطبيق "نور" (NOOR - org.noor.noor)، وهو تطبيق إسلامي رقمي مكرس لتوفير المصحف الشريف والأدعية النبوية ومواقيت الصلاة وفق معايير برمجية وحقوقية صارمة، حيث يلتزم التطبيق بسياسة صارمة تنص على خلوّه التام من أي إعلانات تجارية، وعدم فرض أي رسوم اشتراك على الاستماع إلى القرآن الكريم، مع الحفاظ التام والكامل على سلامة النص والترتيل دون أي تجزئة غير لائقة أو معالجة صوتية مشوهة.



نظراً لما تمثله تسجيلات المصحف المرتل الصادرة عن مجمعكم العامر (خاصة تلاوات أصحاب الفضيلة: الشيخ علي بن عبد الرحمن الحذيفي، والشيخ إبراهيم الأخضر، والشيخ محمد أيوب) من مرجعية إسلامية عليا في صحة التلاوة وضبط أحكام التجويد؛ فإننا نلتمس من فضيلتكم التكرم بالموافقة على:



1. منح ترخيص مؤسسي أو إذن رقمي غير حصري لتطبيق "نور" لإتاحة بث التلاوات المرتلة الرسمية المعتمدة للمجمع عبر الإنترنت لعموم المستخدمين.

2. التصريح بتنزيل الآيات والسور مؤقتاً في ذاكرة الجهاز (Local Caching) لتمكين المسلمين من الاستماع إلى كتاب الله تعالى في وضع عدم الاتصال (Offline Mode).

3. اعتماد التطبيق واستلام الروابط الرسمية المباشرة (CDN URLs) المعتمدة من المجمع لضمان موثوقية السند الرقمي وجودة الملفات الصوتية.



ونؤكد لفضيلتكم التزامنا التام بما يلي:

- العزو الكامل والواضح لمجمع الملك فهد لطباعة المصحف الشريف داخل التطبيق وفي شاشات التعريف والإسناد.

- عدم إدخال أي تعديل أو دمج أو مؤثرات صوتية على التلاوات بأي حال من الأحوال.

- الالتزام التام بكافة الضوابط والمعايير التي تقررونها لحماية قدسية التلاوة.



شاكرين لفضيلتكم حسن التعاون ومثمنين جهودكم العظيمة، ونتطلع إلى توجيهكم الكريم وموافقتكم الخطية."""

arabic_new = """الموضوع: استفسار تقني وتشغيلي بشأن الاستفادة من الإذن العام للتسجيلات الرقمية في تطبيق "نور" (NOOR)

إلى: الأمانة العامة لمجمع الملك فهد لطباعة المصحف الشريف
وزارة الشؤون الإسلامية والدعوة والإرشاد
المملكة العربية السعودية
البريد الإلكتروني: info@qurancomplex.gov.sa

السلام عليكم ورحمة الله وبركاته، أما بعد:

يطيب لنا أن نرفع إلى مقامكم الكريم وافر التقدير والامتنان لجهود مجمع الملك فهد المباركة والرائدة في خدمة كتاب الله تعالى ونشره في أرجاء المعمورة بأعلى معايير الإتقان والدقة، وتحديداً ما تفضلتم به عبر بوابة المطورين (qc-dev.qurancomplex.gov.sa/quran-audios/) من إتاحة مباركة صريحة تنص على:
«التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة».

نود إحاطة فضيلتكم علماً بأننا قمنا باعتماد التسجيلات الرسمية الصادرة عن مجمعكم العامر (تلاوات أصحاب الفضيلة: الشيخ علي بن عبد الرحمن الحذيفي، والشيخ إبراهيم الأخضر، والشيخ محمد أيوب) كخيار رسمي معتمد للبث المباشر داخل تطبيق "نور" (NOOR - org.noor.noor)، وهو تطبيق إسلامي رقمي غير تجاري تماماً (خالٍ من أي إعلانات أو اشتراكات أو أرباح)، مع الالتزام التام بعدم إدخال أي تعديل صوتي والعزو الكامل للمجمع.

وحيث نحرص على أعلى معايير الامتثال والجاهزية التقنية، نرجو من فضيلتكم التكرم بإفادتنا بشأن النقاط التشغيلية التالية:
1. روابط البث المباشر (Global CDN): لاحظنا أن خادم التطوير (qc-dev.qurancomplex.gov.sa:443) يتعذر الاتصال به في بعض الأوقات من خارج المملكة نتيجة قيود الجدار الناري للشبكة؛ فنرجو تزويدنا بروابط خادم التوزيع المعتمد دولياً (Production CDN URLs) لضمان استقرار البث للمسلمين حول العالم، وتجنب استخدام أي مرايا وسيطة غير رسمية.
2. نطاق الحفظ المؤقت للتطبيق (Offline Caching): هل يشمل الإذن العام إمكانية قيام المستخدم بحفظ السور مؤقتاً في ذاكرة جهازه للاستماع في حال انقطاع الإنترنت، علماً بأننا قمنا بتعطيل التنزيل غير المتصل احترازياً لحين استيضاح ذلك منكم؟
3. العزو والشعار: نرجو تزويدنا بالصيغة والشعار المعتمدين لتوثيق العزو للمجمع في واجهات التطبيق."""

english_old = """Subject: Request for Institutional Permission to Stream and Cache Medina Mus'haf Murattal Audio Recitations in NOOR App



To: General Secretariat of the King Fahd Glorious Quran Printing Complex (KFGQPC)

Ministry of Islamic Affairs, Dawah and Guidance

Medina, Kingdom of Saudi Arabia

Email: info@qurancomplex.gov.sa



Peace and blessings of Allah be upon you.



We extend our deepest respect and gratitude for the pioneering and blessed efforts of the King Fahd Glorious Quran Printing Complex in preserving, printing, and disseminating the Holy Quran across the globe with unmatched excellence and precision.



We would like to introduce NOOR (org.noor.noor), a modern digital Islamic application dedicated to serving the Holy Quran, authentic prophetic supplications, and prayer times under strict theological and intellectual property standards. NOOR strictly enforces a zero-advertisement policy and requires no subscription fees for listening to the Holy Quran, ensuring complete sanctity and fidelity to the recited divine revelation without synthetic alterations or intrusive commercialization.



Because the official Murattal recitations produced by your esteemed Complex (specifically the esteemed recitations of Sheikh Ali Al-Hudhaify, Sheikh Ibrahim Al-Akhdar, and Sheikh Muhammad Ayyub) represent the highest benchmark of Tajweed accuracy and Quranic authenticity worldwide, we respectfully request your formal authorization for:



1. A non-exclusive, non-transferable digital permission granting NOOR the right to stream the Complex's official Murattal audio recitations to end users.

2. Permission for users to locally cache Surah and Ayah audio files on their mobile devices for offline devotional listening.

3. Access to official, authenticated direct audio endpoints or media archives maintained by the Complex to ensure pristine acoustic fidelity.



We hereby formally guarantee:

- Prominent and permanent institutional attribution to the King Fahd Glorious Quran Printing Complex in the application's interface and provenance registers.

- Zero audio alteration, pitch modification, acoustic tampering, or background additions.

- Complete adherence to any regulatory, operational, or technical guidelines mandated by the Complex.



We look forward to your guidance and formal authorization."""

english_new = """Subject: Operational & Technical Inquiry regarding Public Application Grant for KFGQPC Digital Recitations

To: General Secretariat of the King Fahd Glorious Quran Printing Complex (KFGQPC)
Ministry of Islamic Affairs, Dawah and Guidance
Medina, Kingdom of Saudi Arabia
Email: info@qurancomplex.gov.sa

Peace and blessings of Allah be upon you.

We express our sincere gratitude for the monumental efforts of the King Fahd Glorious Quran Printing Complex in serving and distributing the Holy Quran, and particularly for the official public authorization published on the Developer Audio Portal (qc-dev.qurancomplex.gov.sa/quran-audios/):
"Digital recitations are available free for public use in computer applications, websites, and broadcast channels, inside and outside the Kingdom."

NOOR (org.noor.noor) is a non-commercial, zero-ad, zero-subscription digital Islamic mobile application. In accordance with your official public authorization, we have integrated the official Murattal recitations produced by your esteemed Complex (Sheikh Ali ibn Abdur-Rahman Al-Hudhaify, Sheikh Ibrahim Al-Akhdar, and Sheikh Muhammad Ayyub) as our licensed in-app audio streaming option, accompanied by full attribution to the Complex and strict acoustic preservation.

To ensure pristine technical operation and intellectual property compliance worldwide, we respectfully request your guidance on three operational matters:
1. Public CDN Endpoints: Requests to qc-dev.qurancomplex.gov.sa:443 from non-Saudi IP addresses currently experience perimeter firewall connection timeouts. We respectfully inquire whether the Complex maintains public production CDN endpoints or a media mirror optimized for international mobile applications, to avoid reliance on unauthorized third-party mirrors.
2. Offline Caching Scope: While in-app streaming is active, user-initiated offline downloading has been kept strictly disabled fail-closed in NOOR. We seek confirmation on whether local caching for offline listening in areas with poor internet connectivity falls within the permitted scope of the public application grant.
3. Official Emblem & Attribution: We welcome your guidance on the approved logo asset and exact wording formula for displaying attribution to the Complex in our mobile interface."""

text = text.replace(arabic_old, arabic_new)
text = text.replace(english_old, english_new)

with open(path, 'w', encoding='utf-8') as f:
    f.write(text)

print('Updated bilingual KFGQPC drafts in register!')
