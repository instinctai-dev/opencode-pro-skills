# opencode-pro-skills

حزمة skills احترافية + طريقة شغل لـ [opencode](https://opencode.ai)، بنفس صيغة `SKILL.md` اللي بتتستخدم في Claude Code.
A pack of 30 skills and a working method (AGENTS.md) for opencode, tuned for Flutter/APK, Cloudflare Workers, Telegram bots, Supabase, Arabic RTL and free hosting.

## التركيب على الموبايل (Termux)

```sh
pkg install git -y
git clone https://github.com/instinctai-dev/opencode-pro-skills
cd opencode-pro-skills
sh install.sh
```

ده بينسخ الـ skills إلى `~/.config/opencode/skills` وملف `AGENTS.md` إلى `~/.config/opencode/AGENTS.md` (بياخد نسخة احتياطية لو فيه واحد قديم). شغّل opencode من جديد.

تركيب يدوي لمشروع واحد: انسخ فولدر `skills/` إلى `.opencode/skills/` جوه المشروع و `AGENTS.md` لجذر المشروع.

## التحديث

لتحديث الـ skills لآخر نسخة، اسحب التغييرات وشغّل التركيب تاني. الـ `AGENTS.md` القديم بيتحفظ في `AGENTS.md.bak`.

```sh
cd opencode-pro-skills
git pull
sh install.sh
```

## الإزالة أو الرجوع لنسخة قديمة

لو عايز تشيل الحزمة من التركيب العام، امسح فولدرات الـ skills اللي جاية من الحزمة بس (مش الفولدر كله، عشان متشيلش skills بتاعتك)، وارجّع `AGENTS.md` من النسخة الاحتياطية:

```sh
cd ~/.config/opencode/skills
rm -rf plan-before-build ship-workflow flutter-apk-github-actions flutter-arabic-rtl \
       cloudflare-workers telegram-bot-workers supabase-rls security-no-secrets \
       free-hosting-picker github-repo-setup debug-and-review app-product-polish \
       security-hardening-audit security-pentest-and-fix \
       codebase-onboarding root-cause-debugging code-review testing-strategy safe-refactoring schema-design api-design performance-work git-and-release docs-that-work find-skill \
       save-before-push agent-memory working-standard saas-product secure-defaults
mv ~/.config/opencode/AGENTS.md.bak ~/.config/opencode/AGENTS.md
```

`install.sh` بيحفظ الـ `AGENTS.md` القديم في `AGENTS.md.bak` قبل ما يستبدله، فالسطر الأخير بيرجّع نسختك. لو مفيش `.bak`، امسح الملف الجديد بس.

ولمشروع واحد: امسح `.opencode/skills` من جذر المشروع، وارجّع `AGENTS.md` بتاعك لو كان موجود.

## الـ skills

| Skill | تستخدمه إمتى |
|---|---|
| plan-before-build | قبل أي ميزة أو تطبيق |
| ship-workflow | قبل الرفع والتسليم |
| flutter-apk-github-actions | بناء APK بالسحابة من غير Android SDK |
| flutter-arabic-rtl | واجهات Flutter عربي RTL |
| cloudflare-workers | APIs وwebhooks على الطبقة المجانية |
| telegram-bot-workers | بوتات تليجرام على Workers |
| supabase-rls | قاعدة بيانات وحماية RLS |
| security-no-secrets | منع تسريب المفاتيح |
| free-hosting-picker | اختيار استضافة مجانية وحدودها |
| github-repo-setup | إنشاء ريبو احترافي |
| debug-and-review | تصحيح الأخطاء والمراجعة |
| app-product-polish | تحويل النموذج لمنتج |
| security-hardening-audit | مراجعة أمان 12 خطوة على مشروع موجود قبل الإطلاق |
| security-pentest-and-fix | اختبار اختراق لمشروعك بالكود والداتابيز، إثبات كل ثغرة، وبعدها الإصلاح وإعادة الاختبار |
| codebase-onboarding | فهم ريبو مش متعرف عليه قبل ما تعدّل فيه |
| root-cause-debugging | تصحيح عطل لحد السبب الحقيقي مش تخمين |
| code-review | مراجعة diff أو PR قبل الدمج |
| testing-strategy | اختبارات تمسك الأعطال اللي بترجع تاني |
| safe-refactoring | تعديل كود شغال من غير ما تكسره |
| schema-design | تصميم الداتابيز والميجريشن |
| api-design | تصميم API يقعد مع تغيير العملاء |
| performance-work | البطء: قياس، سبب، إصلاح، رقم قبل وبعد |
| git-and-release | الكوميت والفروع والنسخ والإصدار والرجوع |
| docs-that-work | README ودليل تشغيل حد غريب يفهمه |
| find-skill | يلاقي السكيل المناسب للمهمة، ويقول لو مفيش |
| save-before-push | احفظ محليًا وتأكد إن الملف موجود قبل أي push |
| agent-memory | تسجيل اللي اتعلمته بشكل يكمل بعد الجلسة |
| working-standard | معيار الشغل: امتى تقرا وامتى تعدّل |
| saas-product | من سوفتوير شغال لمنتج بيتباع: حسابات، خطط، فلوس، تشغيل |
| secure-defaults | أمان من أول سطر كود وبوابة قبل كل deploy |

## كيف opencode بيلاقيها

حسب وثائق opencode ([skills](https://opencode.ai/docs/skills/)): بيدور في `~/.config/opencode/skills` (عام) و `.opencode/skills` (مشروع)، وكمان `~/.claude/skills` و `~/.agents/skills`. كل فولدر فيه `SKILL.md` بيبقى skill، والموديل بيحمّله بأداة `skill` حسب الـ `description`.

## حدود

- الـ skills تعليمات للموديل، مش كود بيشتغل لوحده، والنتيجة بتعتمد على الموديل اللي بتستخدمه.
- لسه متجربتش على opencode فعلي على الموبايل، التركيب والصيغة متأكدة من الوثائق الرسمية بس.
- أرقام الحدود المجانية (Cloudflare, Supabase, ...) بتتغير، راجع صفحات الأسعار.

License: MIT
