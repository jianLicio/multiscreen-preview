# Multiscreen Preview

🇺🇸 **English** · [🇧🇷 Português](#português) · [🇪🇸 Español](#español) · [🇨🇳 简体中文](#简体中文)

Run your Flutter app on an Android phone and see the same session in a browser at phone, tablet, foldable and desktop window sizes.

**Multiscreen Preview is currently free.** No account, payment or manual activation key is required. Your preview runs locally.

## Installation

Use Windows x64, Flutter 3.47 or newer with Dart 3.13+, the Android SDK, Git and VS Code. Make sure `flutter`, `dart`, `git` and `code` are available in your terminal.

Add this entry to the existing `dev_dependencies` section of your Flutter app’s `pubspec.yaml`. If files under `lib/` import the SDK, put the entry under `dependencies` instead.

```yaml
dev_dependencies:
  multiscreen_preview:
    git:
      url: https://github.com/jianLicio/multiscreen-preview.git
      ref: main
```

Run these commands at the root of the Flutter app.

```powershell
flutter pub get
dart run multiscreen_preview:setup
```

Setup downloads the matching [Windows runtime](https://github.com/jianLicio/multiscreen-preview/releases), checks its SHA-256 digest, installs the VS Code extension and configures **Run and Debug**. The runtime includes Node.js.

1. Reload VS Code and connect a physical Android phone with USB debugging enabled.
2. Accept the USB debugging prompt on the phone.
3. Choose the **Visual Preview** configuration for your app and press **F5**.

### Updates

The lockfile records a specific Git commit. To update to the latest compatible commit on `main`, run the following commands and review the lockfile changes.

```powershell
flutter pub upgrade multiscreen_preview
dart run multiscreen_preview:setup
```

### Offline use

Connect to the internet for installation and the first session. The preview checks a signed authorization on GitHub at startup and once a day during use. You can work offline until the current authorization expires, up to 30 days from issuance. Reconnect to renew. If the publisher ends access, connected installations stop at the next successful check and offline installations stop at expiry.

## Português

**O Multiscreen Preview é gratuito por enquanto.** Rode seu app Flutter em um celular Android e acompanhe a mesma sessão no navegador em tamanhos de telefone, tablet, dobrável e janela.

1. No Windows x64, instale Flutter 3.47 ou superior com Dart 3.13+, Android SDK, Git e VS Code. Verifique se o terminal reconhece o comando `code`.
2. Copie a dependência da [instalação](#installation) para o `pubspec.yaml`. Use `dependencies` se o app importar o pacote em `lib/`. Na raiz do app, execute `flutter pub get` e depois `dart run multiscreen_preview:setup`.
3. Recarregue o VS Code, conecte um celular Android físico e autorize a depuração USB. Em **Executar e Depurar**, selecione a prévia visual e pressione **F5**.

O painel roda localmente. A instalação e a primeira sessão exigem internet. O preview consulta a autorização assinada no GitHub ao abrir e uma vez por dia durante o uso. Você pode trabalhar offline até o vencimento, no máximo 30 dias após a emissão. Se a oferta terminar, o acesso se encerra na próxima consulta bem-sucedida ou no vencimento da autorização offline.

Para atualizar a versão fixada no `pubspec.lock`, execute `flutter pub upgrade multiscreen_preview` e repita o setup.

## Español

**Multiscreen Preview es gratuito por ahora.** En Windows x64, instala Flutter 3.47 o posterior con Dart 3.13+, Android SDK, Git y VS Code. Agrega la dependencia de la [instalación](#installation) a tu `pubspec.yaml`. Desde la raíz de la app, ejecuta `flutter pub get` y `dart run multiscreen_preview:setup`. Vuelve a cargar VS Code, conecta un teléfono Android físico, autoriza la depuración USB, selecciona la vista previa y pulsa **F5**.

La sesión se ejecuta en tu equipo. La instalación y el primer uso requieren conexión. Se comprueba la autorización firmada al iniciar y una vez al día durante el uso. Puedes trabajar sin conexión hasta su vencimiento, como máximo 30 días desde la emisión. Si se retira el servicio, el acceso termina en la siguiente comprobación correcta o al vencer la autorización sin conexión.

## 简体中文

**Multiscreen Preview 目前免费使用。** 请在 Windows x64 上安装 Flutter 3.47 或更高版本、Dart 3.13 或更高版本、Android SDK、Git 和 VS Code。按[安装说明](#installation)将依赖项添加到 `pubspec.yaml`，然后在应用根目录依次运行 `flutter pub get` 和 `dart run multiscreen_preview:setup`。重新加载 VS Code，连接 Android 真机并授权 USB 调试，选择预览配置后按 **F5**。

预览在本机运行。安装和首次使用需要联网。启动时和使用期间每天都会检查签名授权。离线使用期限为授权签发后最多 30 天。如果发布者停止提供服务，联网用户将在下次成功检查时停止使用，离线用户将在授权到期时停止使用。
