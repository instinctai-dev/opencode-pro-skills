# opencode-pro-skills

حزمة skills احترافية + طريقة شغل لـ [opencode](https://opencode.ai)، بنفس صيغة `SKILL.md` اللي بتتستخدم في Claude Code.
A pack of 12 skills and a working method (AGENTS.md) for opencode, tuned for Flutter/APK, Cloudflare Workers, Telegram bots, Supabase, Arabic RTL and free hosting.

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

## كيف opencode بيلاقيها

حسب وثائق opencode ([skills](https://opencode.ai/docs/skills/)): بيدور في `~/.config/opencode/skills` (عام) و `.opencode/skills` (مشروع)، وكمان `~/.claude/skills` و `~/.agents/skills`. كل فولدر فيه `SKILL.md` بيبقى skill، والموديل بيحمّله بأداة `skill` حسب الـ `description`.

## حدود

- الـ skills تعليمات للموديل، مش كود بيشتغل لوحده، والنتيجة بتعتمد على الموديل اللي بتستخدمه.
- لسه متجربتش على opencode فعلي على الموبايل، التركيب والصيغة متأكدة من الوثائق الرسمية بس.
- أرقام الحدود المجانية (Cloudflare, Supabase, ...) بتتغير، راجع صفحات الأسعار.

License: MIT
