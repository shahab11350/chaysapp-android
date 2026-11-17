# CHAYSA app revision tracker

## Requested changes — version 1.2.0
- [x] Keep the home screen free of product listings and prices; show products only after the customer chooses Products.
- [x] Keep a clean home screen with clear action buttons.
- [x] Keep Invite Friends and Q&A inside the expandable “امکانات بیشتر” menu, not as bottom navigation items.
- [x] Replace the old More tab with the expandable “امکانات بیشتر” menu.
- [x] Put search in a compact field with a magnifying-glass icon in the top app bar.
- [x] Keep only Home and Products in the bottom navigation.
- [x] Remove home-page product categories and featured-product suggestions.
- [x] Show a small Music icon on the home screen; retain Music in the More menu.
- [x] Show Jalali and Gregorian dates together in a circular calendar.
- [x] Show a circular analog clock, styled with the website's green/gold palette.
- [x] Combine the “از عطر چای...” copy and the main introduction into one continuous text.
- [x] About page: state that currently only quality products from Taksoo are offered.
- [x] Tutorials: explain that the videos help customers make informed choices; open the tutorials section on the website.
- [x] Remove Telephone as a Q&A response method in the app.
- [x] Add an Exit button to the home screen and make the farewell action close the app rather than returning to its home route.

## Remaining / verification
- [ ] Verify the invitation URL and repair the Railway domain/deployment issue. The `invitation.html` page exists in the `chaysa-store` GitHub repository, but the live `chaysa.up.railway.app` address returned a Railway “Not Found / domain provisioned” page during testing. Do not silently switch customers to the backup deployment.
- [ ] Test the Q&A submission end-to-end and confirm the website has no Telephone option.
- [ ] Verify the tutorials link and actual page on the live production domain.
- [ ] Compare the circular clock/calendar rendering against the website on a real Android device.
- [ ] Design and integrate the Chaysa cup mascot as a lightweight 3D asset/animation only after selecting an optimized format; avoid adding a heavy 3D engine or large bundled media without measuring APK size.
- [ ] Perform full customer-facing website feature audit and close any remaining app parity gaps.
- [ ] Test app exit behavior on Android devices.
- [ ] Measure final APK size and verify installation/update signing strategy before release.

## Design constraints
- Preserve the approved CHAYSA logo artwork exactly; do not redraw or alter its lettering, leaves, colors, or underline.
- Keep APK size modest; prefer optimized/vector or compressed assets and lazy loading.
- Do not expose administrative panels or credentials in the customer app.
- Product checkout continues on the website when the customer taps “تکمیل سفارش”.


## 2026-11-17 — Independent native app scope
- Confirmed product direction: a standalone Flutter app with its own mobile UX, containing all public site content and customer capabilities, including CHAYSA health advisor.
- Website opening is optional only; it must not be required for normal app journeys.
- Created `docs/INDEPENDENT_APP_PRODUCT_PLAN.md` with architecture, scope, safety gates, audit findings, phases, and acceptance criteria.
- Initial code audit: product list currently syncs by parsing `products.html`; order flow redirects to the website; native checkout/payment not verified; Q&A uses a separate Cloudflare Worker requiring ownership/data-flow audit; native health advisor not verified.
- No app runtime code changed, no merge, no APK release, and no production deployment.

- Follow-up audit of site `server.js`: public product/order/question/guide endpoints mapped. Current health guide prepares external Google searches; it does not generate medical answers. No public customer order lookup/account endpoint was found in the inspected route list. See section 8 of the product plan.

- Build audit: current CI performs analyze, three existing tests and debug APK build; release workflow warns that a temporary debug key is unsuitable for stable updates if signing secrets are unavailable. PR #5 CI run 44038227172 was in progress at last check; no test/build success claimed.

- First implementation: replaced HTML scraping for product sync with GET /api/products and added validation for active rows with non-empty name/category/SKU and positive server price; added a parser unit test. CI result pending.


## 2026-11-17 — پیگیری خطای CI و ممیزی Android
- [x] انتقال آزمون parser محصولات به داخل تابع `main()`؛ خطای نحوی سطح فایل رفع شد (commit `d2fa48d8d139ac0160a68ef082e419fa8db03d52`).
- [x] تأیید قرارداد کدی `GET /api/products`: آرایه مستقیم، فیلدهای seed شامل name/sku/price/category/image/active؛ آزمون زنده endpoint هنوز انجام نشده است.
- [x] کشف مانع build: پوشه `android/` در ریشه شاخه فعلی اپ وجود ندارد؛ scaffold اندروید هنوز باید ساخته و ممیزی شود.
- [ ] دریافت نتیجه نهایی CI run `44038955757`؛ نتیجه هنوز در حال اجراست.
- [ ] ساخت و آزمون scaffold Android و تولید APK آزمایشی در CI.
- [ ] طراحی API امن حساب مشتری، پرداخت و رهگیری سفارش؛ در حال حاضر routeهای لازم در سرور بررسی‌شده موجود نیستند.


## 2026-11-17 — بازیابی ساخت Android در CI
- [x] علت شکست Build در run `44038955757`: نبود `android/app/build.gradle`؛ Analyze و هر ۴ تست موفق بودند.
- [x] بازیابی مرحله ساخت scaffold از سابقه workflow موفق: `flutter create --platforms=android --org com.chaysa --project-name chaysapp .`.
- [x] تغییر Build به ARM64 و نام‌گذاری artifact `chaysapp-debug-apk-arm64`.
- [ ] نتیجه CI run `44039180342` و وجود artifact را تأیید کن.
- [ ] scaffold Android را به‌صورت پایدار و بازبینی‌شده در مخزن ثبت کن؛ CI فعلی آن را فقط در runner می‌سازد.

## 2026-11-17 — اتصال پرسش‌وپاسخ به API اصلی
- [x] جایگزینی endpoint ریشه Cloudflare Worker با `${site}api/questions` در اپ.
- [x] همسان‌سازی payload با قرارداد سرور: firstName, lastName, question, telegramUsername.
- [x] افزودن آزمون واحد ساخت payload و مدیریت timeout/بستن اتصال.
- [ ] تأیید CI run `44039319745` شامل Analyze، تمام تست‌ها و ساخت APK ARM64.
- [ ] آزمون end-to-end کنترل‌شده پس از هماهنگی؛ هیچ پرسش آزمایشی به گیرندگان واقعی تلگرام ارسال نشده است.
## 2026-11-17 — صحت قیمت در حالت fallback
- [x] نشانگر `priceVerified` برای تفکیک داده سرور از fallback محلی اضافه شد.
- [x] قیمت fallback در کارت و صفحه جزئیات به‌عنوان قیمت معتبر نمایش داده نمی‌شود.
- [x] آزمون واحد برای fallback و داده parser به‌روزرسانی شد.
- [ ] نتیجه CI پس از تغییر اخیر و ساخت APK ARM64 تأیید شود.


## 2026-11-17 — سبد خرید و ثبت سفارش بومی
- [x] افزودن محصول دارای قیمت تأییدشده به سبد و نمایش تعداد در نوار بالا.
- [x] صفحه سبد: افزایش/کاهش تعداد، حذف قلم و جمع تقریبی؛ سقف تعداد هر قلم مطابق API برابر ۹۹.
- [x] فرم checkout بومی با فیلدهای لازم API موجود و تأیید صحت اطلاعات.
- [x] ارسال SKU/qty و محاسبه مجدد قیمت توسط سرور؛ بدون تغییر server.js یا قواعد تجاری.
- [x] نمایش شناسه و فاکتور، گزارش جداگانه وضعیت اعلان مدیران و تحویل فاکتور به مشتری، و جلوگیری از ارسال دوباره پس از پاسخ موفق.
- [x] افزودن آزمون payload سفارش و تبدیل ارقام فارسی/عربی؛ آزمون UI سبد خرید نیز افزوده شد.
- [ ] نتیجه CI آخرین commit `de966cf6d226ebbf6056d79dfa96ac9d5c91b42a` را تأیید کن.
- [ ] آزمون end-to-end با سفارش واقعی فقط پس از هماهنگی؛ هیچ سفارش آزمایشی ثبت نشده است.
- [ ] حساب مشتری، رهگیری سفارش و پرداخت آنلاین در فاز مستقل پس از طراحی API امن.



## 2026-11-17 — نتیجه میانی CI سبد خرید و checkout
- [x] `flutter analyze --no-fatal-infos` موفق در run `44043471269` (commit `b1747b2479e46229bfc577b04cc383ca4e55ac9b`).
- [x] `flutter test` موفق در همان run؛ شامل آزمون‌های قبلی، payload سفارش، تبدیل ارقام و UI سبد خرید.
- [ ] ساخت APK ARM64 و بارگذاری artifact در همان run هنوز در حال اجراست؛ تا دریافت نتیجه نهایی، APK جدید تأیید نشده است.


## 2026-11-17 — همسان‌سازی فهرست استان و شهر اپ با سایت
- [x] ممیزی منبع واقعی استان/شهر در checkout سایت: `/iran-locations.json`.
- [x] جایگزینی ورودی متنی استان/شهر در اپ با dropdown وابسته، بر پایه همان داده سمت سرور.
- [x] افزودن parser و آزمون واحد جداسازی شهرها با `province_id`.
- [ ] نتیجه نهایی CI run `44052136621` (Analyze/Test/Build و artifact) را بررسی و ثبت کن.
- [ ] آزمون UI فرم انتخاب استان/شهر روی دستگاه/شبیه‌ساز.
- [ ] بررسی مجدد قرارداد checkout و وضعیت اعلان مدیریتی؛ قابلیت ارسال اعلان روبیکای مدیر در سایت و اپ هر دو باید پیش از پذیرش نهایی اصلاح شود.


## 2026-11-17 — طرح امنیتی حساب مشتری و رهگیری سفارش
- [x] ممیزی مسیرهای واقعی سفارش و احراز هویت در server.js شاخه عملیاتی.
- [x] ثبت طرح ورود با challenge یک‌بارمصرف از طریق ربات پیام‌رسان، session کوتاه‌عمر و refresh token چرخشی.
- [x] تعیین الزام کنترل مالکیت در سمت سرور و محدودیت مشاهده سفارش‌های قدیمی.
- [x] ممنوعیت استفاده اپ مشتری از مسیرهای مدیریتی.
- [ ] بررسی و تأیید قرارداد API و threat model پیش از هر پیاده‌سازی سرور.
- [ ] پیاده‌سازی و آزمون API امن فقط پس از مجوز جداگانه برای تغییر server logic.


## 2026-11-17 — اشتراک‌گذاری دعوت‌نامه در Android
- [x] افزودن وابستگی share_plus.
- [x] افزودن دکمه اشتراک‌گذاری از طریق Android system share sheet.
- [x] حفظ کپی متن و لینک و گزینه ارسال مستقیم تلگرام.
- [ ] بررسی CI و سازگاری وابستگی با نسخه Flutter پروژه.
- [ ] آزمون روی گوشی واقعی با پیام‌رسان‌های نصب‌شده؛ دسترس‌پذیری هر مقصد به دستگاه وابسته است.


## 2026-11-17 — راهنمای بومی خرید و خدمات
- [x] افزودن صفحه بومی راهنمای خرید و خدمات به منوی اپ.
- [x] دریافت دسته‌ها و پرسش‌های پیشنهادی از API واقعی `/api/guide/bootstrap`.
- [x] ارسال پرسش با قرارداد فعلی `/api/guide/resolve` و اعتبارسنجی دقیق URL جست‌وجوی برگشتی.
- [x] نمایش هشدار عدم ورود اطلاعات شخصی، سفارش یا پرداخت و عدم ادعای پاسخ تخصصی.
- [x] اصلاح صفحه ویدئوها برای نمایش وضعیت واقعی محتوای منتشرشده، بدون هدایت غیرضروری به وب‌سایت.
- [ ] نتیجه CI پس از تغییر راهنمای بومی و وابستگی share_plus را بررسی کن.
- [ ] آزمون تعامل صفحه راهنما روی شبیه‌ساز/دستگاه.


## 2026-11-17 — آزمون‌های امنیتی راهنمای خرید
- [x] جداسازی parser دسته‌ها و پرسش‌های پیشنهادی.
- [x] محدودکردن دسته‌های عمومی به services و custom.
- [x] جداسازی payload و خالی نگه‌داشتن فیلدهای SKU/دارو.
- [x] محدودسازی URL خروجی به HTTPS و Google Search با میزبان و مسیر دقیق.
- [x] افزودن آزمون واحد برای URLهای مجاز و مواردی مانند HTTP، دامنه مشابه و مسیر redirect.
- [ ] اجرای موفق CI روی آخرین commit.
- [ ] آزمون رفتاری صفحه راهنما با پاسخ Mock شبکه.


## 2026-11-17 — آزمون اعتبارسنجی پرسش مشتری
- [x] استخراج اعتبارسنجی فرم پرسش به تابع مستقل قابل آزمون.
- [x] حفظ قرارداد فعلی ارسال پرسش به `POST /api/questions`.
- [x] افزودن کنترل سقف ۲۰۰۰ نویسه مطابق قرارداد سرور.
- [x] افزودن آزمون نام ناقص، آیدی نامعتبر، لینک، متن خالی و پرسش معتبر.
- [ ] تأیید نتیجه Analyze و Test در CI روی آخرین commit.


## 2026-11-17 — وضعیت CI پس از اصلاح اعتبارسنجی پرسش
- [x] بررسی لاگ اجرای ناموفق میانی `44053314461`: Analyze به‌دلیل تعریف تکراری بخش‌هایی از `lib/main.dart` شکست خورد.
- [x] بازیابی منبع از نسخه سالم شاخه و اعمال مجدد اعتبارسنجی با جایگزینی دقیق؛ بررسی readback نشان داد کلاس‌های `BuyingServicesGuidePage` و `QuestionPage` هرکدام فقط یک‌بار تعریف شده‌اند.
- [x] آزمون‌های راهنمای خرید و اعتبارسنجی پرسش در `test/widget_test.dart` ثبت شده‌اند.
- [ ] اجرای CI روی commit اصلاح‌شده `edd8a8f8b69cbc2a3ffd460afe9594606359210d`؛ run `44053526448` در زمان ثبت هنوز در مرحله Set up Flutter است.
- [ ] تا موفقیت Analyze/Test/Build و ایجاد artifact، APK قابل تحویل اعلام نشود.


## 2026-11-17 — هویت رنگی اپ چایسا
- [x] استخراج رنگ‌های واقعی سایت از CSS فایل `index.html` در شاخه عملیاتی: سبز `#173B2B`، سبز مکمل `#244B37`، طلایی `#B99B55`، زمینه `#F7F5EF`، متن `#26372B` و طلایی روشن `#E6CC85`.
- [x] بررسی `lib/main.dart`: رنگ‌های اصلی اپ از قبل با پالت سایت همسان‌اند؛ تغییر کد رنگ لازم نبود.
- [x] تصمیم طراحی: حفظ هویت رنگی سایت با رابط و چیدمان بومی و اختصاصی موبایل.
- [ ] بازبینی کامل صفحات، حالت‌های تعاملی و کنتراست/دسترس‌پذیری پس از تکمیل UI.
- [ ] تأیید ظاهری روی شبیه‌ساز و دستگاه Android واقعی.


## 2026-11-17 — یکپارچه‌سازی Theme بومی اپ
- [x] انتقال تعریف پراکنده Theme از سازنده MaterialApp به تابع مرکزی _buildChaysaTheme() در lib/main.dart.
- [x] حفظ پالت تأییدشده سایت: سبز اصلی، طلایی، زمینه روشن و متن تیره.
- [x] یکسان‌سازی ظاهر فیلدها، حالت focus/error، دکمه‌های اصلی/ثانویه، SnackBar، جداکننده‌ها و نشانگرهای بارگذاری.
- [x] حفظ کنتراست دکمه اصلی با زمینه سبز و متن سفید؛ وضعیت خطا با رنگ مستقل نمایش داده می‌شود.
- [x] اجرای CI روی commit `16b0371de0bf0e8bd0ac8062271845da9bb54a4c` با موفقیت کامل؛ جزئیات در بخش نتیجه نهایی CI ثبت شده است.
- [ ] بازبینی بصری تمام صفحات و کنتراست واقعی روی شبیه‌ساز و دستگاه Android؛ این تغییر به‌تنهایی تأیید دسترس‌پذیری محسوب نمی‌شود.
- [ ] هیچ تغییر production، merge یا انتشار انجام نشده است.


## 2026-11-17 — نتیجه نهایی CI تم مرکزی اپ
- [x] اجرای GitHub Actions روی head شاخه توسعه `16b0371de0bf0e8bd0ac8062271845da9bb54a4c` با موفقیت کامل شد.
- [x] مراحل Flutter setup، ساخت موقت Android scaffold، نصب وابستگی‌ها، Analyze، Test، ساخت APK آزمایشی ARM64 و بارگذاری artifact همگی موفق شدند.
- [x] تعداد و نتیجه تست‌ها در مرحله Test توسط CI موفق گزارش شد؛ هیچ آزمون دستگاه واقعی در این run انجام نشده است.
- [x] artifact آزمایشی `chaysapp-debug-apk-arm64` با حجم 51,869,442 بایت ساخته شد؛ SHA-256: `03d98147bb963511eb38bb30ed0f220e324cd9fc083bd65e34c1589869139a66`.
- [ ] Android scaffold هنوز در runner ساخته می‌شود و فایل‌های پلتفرم Android در این شاخه به‌صورت پایدار ثبت نشده‌اند.
- [ ] نصب و آزمون روی شبیه‌ساز و گوشی واقعی، بررسی applicationId نهایی، بازبینی UI و دسترس‌پذیری باقی است.
- [ ] PR #5 همچنان باز و draft است؛ merge، انتشار و تغییر production انجام نشده است.
- [ ] نقص اعلان مدیریتی روبیکا باید در هر دو بخش سایت و اپ، با حفظ اعلان تلگرام، پیش از پذیرش نهایی اصلاح و با Mock آزموده شود.


## 2026-11-17 — بهبود مسیر شروع خرید در صفحه خانه اپ
- [x] ممیزی صفحه خانه نشان داد دسترسی به دسته‌های محصول از صفحه اصلی مستقیم نبود و مشتری ابتدا باید وارد فهرست محصولات می‌شد.
- [x] سه میان‌بر بومی برای دسته‌های چای، دمنوش و ادویه به صفحه خانه اضافه شد؛ انتخاب هرکدام مستقیماً فهرست محصولات را با همان دسته باز می‌کند.
- [x] عبارت زیرعنوان صفحه محصولات با شعار تأییدشده چایسا «فروشگاهی برای طعم‌های تازه» هماهنگ شد.
- [x] آزمون Widget برای بازشدن فهرست محصولات با فیلتر انتخاب‌شده دمنوش اضافه شد.
- [ ] اجرای CI و تأیید Analyze/Test/Build برای commitهای `ae94ebc27783a1c7af06cb4e82441dfb7776f8c0` و `b09522e18ee0439b37ca45ed004587753d940b9c`.
- [ ] بازبینی بصری و آزمون دسترس‌پذیری روی شبیه‌ساز و گوشی واقعی.
- [ ] این تغییر فقط در شاخه feature است؛ هیچ تغییر production، merge یا انتشار انجام نشده است.


## 2026-11-17 — اتصال نوار ناوبری ثابت اپ
- [x] ممیزی نشان داد ویجت `CompactBottomBar` در کد تعریف شده بود اما به `Scaffold` صفحه اصلی متصل نبود؛ بنابراین در تجربه واقعی مشتری دیده نمی‌شد.
- [x] نوار پایین به صفحه اصلی متصل شد و دو مسیر ثابت «خانه» و «محصولات» را نمایش می‌دهد.
- [x] حالت انتخاب‌شده با پس‌زمینه ملایم و متن/آیکون سبز مشخص می‌شود؛ برچسب دسترس‌پذیری و وضعیت selected برای هر مقصد اضافه شد.
- [x] ارتفاع و فاصله تعاملی نوار برای لمس موبایلی بهبود یافت.
- [x] آزمون Widget جابه‌جایی خانه ← محصولات ← خانه اضافه شد.
- [ ] اجرای CI و تأیید Analyze/Test/Build برای تغییرات جدید.
- [ ] بازبینی بصری، کنتراست و اندازه هدف لمسی روی شبیه‌ساز و گوشی واقعی.
- [ ] فقط شاخه feature تغییر کرده است؛ هیچ merge، انتشار یا تغییر production انجام نشده است.


## 2026-11-17 — اصلاح ناوبری تکراری و تست‌های صفحه خانه
- [x] بررسی لاگ CI run `44058362093`: Analyze موفق بود؛ ۱۲ تست موفق و ۴ تست Widget ناموفق شدند. شکست‌ها شامل نبودن متن «مشاهده محصولات» در محدوده قابل ساخت ListView، یافتن دو نمونه CompactBottomBar و دو نمونه کلید ناوبری، و خارج از دید بودن میان‌بر دسته دمنوش بود.
- [x] علت ساختاری ناوبری تکراری در `lib/main.dart` شناسایی شد: نوار پایین هم در `MaterialApp.builder` و هم در `Scaffold.bottomNavigationBar` ساخته می‌شد.
- [x] نوار اضافی از builder حذف شد؛ builder فقط Listener را نگه می‌دارد و یک نوار ثابت از Scaffold صفحه اصلی ارائه می‌شود. commit: `096e1b7ce9558134e8f3ddc00d193acfafd060d2`.
- [x] تست‌های صفحه خانه برای اسکرول تا کنترل‌های خارج از viewport اصلاح شدند. commit: `0e5bfc59bc805f0ce26160eb0c4143cc03d25841`.
- [x] readback هر دو فایل انجام شد: builder دیگر CompactBottomBar اضافه نمی‌کند؛ فقط یک `bottomNavigationBar:CompactBottomBar` در Scaffold باقی است؛ اصلاح اسکرول دو تست در فایل آزمون ثبت شده است.
- [ ] CI جدید run `44060443514` روی head `0e5bfc59bc805f0ce26160eb0c4143cc03d25841`؛ در آخرین بررسی هنوز در مرحله Set up Flutter بود. Analyze/Test/Build و artifact هنوز تأیید نشده‌اند.
- [ ] در صورت موفقیت CI، نصب و آزمون واقعی روی شبیه‌ساز/گوشی و بررسی UI ادامه یابد؛ در صورت شکست، فقط بر اساس log جدید اصلاح شود.
- [ ] هیچ merge، انتشار APK، تغییر production یا تغییر منطق تجاری انجام نشده است.


## 2026-11-17 — پیگیری شکست CI و اصلاح تایمر تعاملات
- [x] لاگ run `44060578196` بررسی شد: Analyze موفق؛ ۱۴ تست موفق و ۲ تست Widget ناموفق؛ علت هر دو، Timer یک‌باره ۱۱۵۰ میلی‌ثانیه‌ای تابع `react()` بود که با اسکرول/تعامل ایجاد می‌شد و پیش از پایان تست تخلیه نشده بود.
- [x] تست‌های صفحه خانه و ناوبری پس از آخرین اسکرول، ۱۲۰۰ میلی‌ثانیه زمان مجازی پیش می‌برند تا timer مربوط به Overlay mascot پایان یابد.
- [x] تغییر فقط در `test/widget_test.dart` ثبت شد؛ commit `738da18db31b290ec0620a02d42a2f6e31b8a6bb`. readback انجام شد و وجود هر دو نقطه pump تأیید شد.
- [ ] CI برای head جدید `738da18db31b290ec0620a02d42a2f6e31b8a6bb` هنوز در فهرست runها مشاهده نشده؛ بنابراین اصلاح آزمون هنوز اجرا و تأیید نشده است.
- [ ] پس از اجرای CI، نتیجه Analyze/Test/Build و artifact بررسی شود. اگر تست timer باز هم شکست خورد، رفتار تست و مدیریت timer/overlay در کد برنامه جداگانه بررسی شود.
- [ ] هیچ merge، انتشار، تغییر production یا تغییر منطق تجاری انجام نشده است.


## 2026-11-17 — نتیجه موفق CI و APK آزمایشی
- [x] CI run `44060959368` روی PR #5 با موفقیت کامل شد؛ Analyze موفق و هر ۱۶ تست خودکار موفق بودند.
- [x] ساخت `app-debug.apk` برای ARM64 و بارگذاری artifact با نام `chaysapp-debug-apk-arm64` موفق شد.
- [x] حجم artifact: `51,865,040` بایت؛ SHA-256: `b787d7b7ff8981bf5658b48849eccd32e23f21644a7acf18ad36dab91879f1df`.
- [ ] Android scaffold همچنان فقط در runner CI تولید می‌شود؛ تثبیت و بازبینی فایل‌های Android در مخزن باقی است.
- [ ] نصب و اجرای APK روی دستگاه واقعی/شبیه‌ساز و تهیه تصویر واقعی از صفحه اصلی هنوز انجام نشده است؛ موفقیت build به‌معنی تأیید UI روی دستگاه نیست.
- [ ] بررسی applicationId نهایی، امضای پایدار نسخه انتشار و آزمون‌های واقعی مسیرهای مشتری باقی است.
- [ ] PR #5 باز و draft باقی می‌ماند؛ هیچ merge، release یا تغییر production انجام نشده است.


## 2026-11-17 — بازخورد نصب و آزمون واقعی APK توسط کاربر
- [x] کاربر APK آزمایشی حاصل از CI run `44060959368` را روی گوشی نصب و اجرا کرد؛ روان و راحت بودن اجرای کلی اپ را تأیید کرد.
- [ ] بخش مستقل «مشاور سلامت» در اپ دیده نشده است. در کد فعلی فقط «راهنمای خرید و خدمات» وجود دارد؛ بخش مشاور سلامت باید با وضعیت «در حال تکمیل» اضافه شود و تا اعتبارسنجی علمی بانک CHAYSA HEALTH هیچ پاسخ پزشکی تأییدنشده‌ای به مشتری نمایش ندهد.
- [ ] در checkout، انتخاب پیام‌رسان تلگرام/روبیکا و فیلد شناسه گفت‌وگو وجود دارد، اما دکمه/پیوند مستقیم برای بازکردن ربات رسمی روبیکا و شروع اتصال وجود ندارد. پیش از افزودن پیوند، نشانی رسمی ربات باید از منبع معتبر پروژه بازیابی و تأیید شود؛ هیچ لینک یا شناسه‌ای حدس زده نشود.
- [ ] دکمه نهایی ثبت سفارش در انتهای فرم بلند قرار دارد و طبق بازخورد کاربر نزدیک لبه/خارج از محدوده دید صفحه می‌رود؛ چیدمان باید با ناحیه اقدام ثابت و سازگار با SafeArea و صفحه‌کلید بازطراحی و روی دستگاه آزموده شود.
- [ ] شخصیت چایسا از نظر کاربر هنوز ناراحت به نظر می‌رسد؛ حالت چهره باید به‌صورت بصری بازطراحی شود تا حس شاد و دوستانه واضح باشد.
- [ ] انتخاب محصول در فهرست فعلی با `Navigator.push(ProductPage)` صفحه جداگانه باز می‌کند؛ تجربه باید در همان فهرست/کارت محصول انجام شود و کنترل‌های فعال کاهش و افزایش تعداد (`−` و `+`) کنار ردیف محصول قرار گیرند، مطابق بازخورد کاربر.
- [ ] این موارد در این مرحله فقط به‌عنوان یافته و نیازمندی ثبت شدند؛ هنوز هیچ کد اصلاحی، تغییر سرور، merge، انتشار یا تغییر production انجام نشده است.
- [ ] نقص جداگانه اعلان مدیریتی روبیکا به ربات خانم بستانی همچنان باید در هر دو بخش سایت و اپ، با حفظ اعلان تلگرام، اصلاح و با Mock آزموده شود؛ این موضوع با اتصال روبیکای مشتری در فرم سفارش یکی نیست.
