# Kali-Reggadi

**Kali-Reggadi v1.0 — By mrreggadi0**

Distribution rootless personnalisée basée sur le rootfs officiel Kali NetHunter ARM64. Elle fonctionne dans Termux sur Android sans accès root. Le projet est destiné à l’apprentissage légal de la cybersécurité sur des systèmes autorisés.

## Fichiers du dépôt

- `kali-reggadi.sh` : installe le système de base et crée le lanceur `start-kali-reggadi.sh`.
- `de-kali-reggadi-xfce4.sh` : installe XFCE4 et TigerVNC.

## Créer le dépôt GitHub

1. Connectez-vous à [github.com](https://github.com/) avec le compte `mrreggadi0`.
2. Ouvrez [github.com/new](https://github.com/new).
3. Saisissez exactement `Kali-Reggadi` dans **Repository name**.
4. Choisissez **Public** si les scripts doivent être téléchargés avec les commandes ci-dessous.
5. Ne créez pas de README automatique, car ce fichier sera envoyé avec les scripts.
6. Cliquez sur **Create repository**.
7. Ajoutez `kali-reggadi.sh`, `de-kali-reggadi-xfce4.sh` et `README.md` à la branche `main`.
8. Les liens utilisés par les commandes sont :
   - `https://raw.githubusercontent.com/mrreggadi0/Kali-Reggadi/main/kali-reggadi.sh`
   - `https://raw.githubusercontent.com/mrreggadi0/Kali-Reggadi/main/de-kali-reggadi-xfce4.sh`

## Installation dans Termux — français

Installez Termux depuis [F-Droid](https://f-droid.org/packages/com.termux/) ou depuis sa source officielle. Évitez de mélanger une ancienne installation Google Play avec celle de F-Droid.

Ouvrez Termux, puis exécutez :

```bash
pkg update -y && pkg upgrade -y
termux-setup-storage
pkg install wget openssl-tool proot -y && hash -r && wget https://raw.githubusercontent.com/mrreggadi0/Kali-Reggadi/main/kali-reggadi.sh && bash kali-reggadi.sh
```

Le script télécharge le rootfs ARM64 depuis l’infrastructure officielle Kali et vérifie sa somme SHA256 avant l’extraction. Le téléchargement peut demander plusieurs gigaoctets d’espace libre.

Démarrez ensuite Kali :

```bash
bash ~/start-kali-reggadi.sh
```

Dans Kali-Reggadi, installez l’interface graphique :

```bash
wget https://raw.githubusercontent.com/mrreggadi0/Kali-Reggadi/main/de-kali-reggadi-xfce4.sh --no-check-certificate && bash de-kali-reggadi-xfce4.sh
```

Après l’installation, toujours dans Kali-Reggadi, démarrez VNC :

```bash
vncserver-start
```

Dans VNC Viewer, ajoutez une connexion à `localhost:1` ou `localhost:5901`. Le mot de passe demandé par l’installeur est `reggadi`. Pour arrêter le serveur :

```bash
vncserver-stop
```

Le bureau XFCE démarre automatiquement lorsque `vncserver-start` est exécuté. La résolution est `1280x720` et VNC écoute seulement sur la machine locale.

## التثبيت في Termux — العربية

ثبّت تطبيق Termux من [F-Droid](https://f-droid.org/packages/com.termux/) أو من المصدر الرسمي. لا تخلط بين نسخة قديمة من Google Play ونسخة F-Droid.

افتح Termux ونفّذ الأوامر التالية:

```bash
pkg update -y && pkg upgrade -y
termux-setup-storage
pkg install wget openssl-tool proot -y && hash -r && wget https://raw.githubusercontent.com/mrreggadi0/Kali-Reggadi/main/kali-reggadi.sh && bash kali-reggadi.sh
```

يقوم السكربت بتنزيل نظام Kali ARM64 من خوادم Kali الرسمية، ثم يتحقق من SHA256 قبل فك الضغط. تأكد من وجود مساحة تخزين كافية.

لتشغيل النظام:

```bash
bash ~/start-kali-reggadi.sh
```

بعد الدخول إلى Kali-Reggadi، ثبّت الواجهة الرسومية:

```bash
wget https://raw.githubusercontent.com/mrreggadi0/Kali-Reggadi/main/de-kali-reggadi-xfce4.sh --no-check-certificate && bash de-kali-reggadi-xfce4.sh
```

لتشغيل خادم VNC:

```bash
vncserver-start
```

افتح تطبيق VNC Viewer وأضف الاتصال `localhost:1` أو `localhost:5901`. كلمة المرور التي يضبطها السكربت هي `reggadi`. لإيقاف الخادم:

```bash
vncserver-stop
```

تبدأ جلسة XFCE تلقائياً عند تشغيل `vncserver-start`. الدقة هي `1280x720`، ولا يستقبل VNC اتصالات من خارج الهاتف.

## Utilisation responsable / الاستخدام المسؤول

Utilisez Kali-Reggadi uniquement sur vos propres appareils, laboratoires ou systèmes pour lesquels vous avez une autorisation explicite. لا تستخدم الأدوات ضد أنظمة أو حسابات لا تملكها أو لا تملك تصريحاً كتابياً لاختبارها.

Le projet utilise `proot` et ne fournit pas un vrai noyau Kali. Il ne donne donc pas les capacités matérielles ou réseau d’une installation rootée. Certaines fonctions de sécurité peuvent être indisponibles dans Termux sans root.

Le mot de passe VNC `reggadi` est volontairement celui demandé pour ce projet. Conservez VNC en mode local et changez ce mot de passe si vous exposez un tunnel ou un autre accès réseau.

## Licence

Ajoutez la licence de votre choix avant de publier le dépôt. Le rootfs téléchargé reste soumis aux conditions de distribution de Kali Linux et de ses composants.
