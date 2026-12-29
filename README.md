# hiratsuka_lints

[![CI](https://github.com/yuseiHiratsuka/hiratsuka_lints/actions/workflows/ci.yml/badge.svg)](https://github.com/yuseiHiratsuka/hiratsuka_lints/actions/workflows/ci.yml)

Flutter アプリの開発で使う 6 つのルールをまとめた [Dart Analyzer Plugin](https://dart.dev/tools/analyzer-plugins) です。
Riverpod、go_router、テーマ管理、画像の読み込み、Widget の分割に関するコードを IDE と `dart analyze` でチェックします。

全ルールが既定で有効です。プロジェクトに合わせて[個別に無効化](#特定のルールを無効化する)できます。

## 導入方法

利用側のパッケージまたはワークスペースのルートにある `analysis_options.yaml` で、トップレベルの `plugins` に追加します。
既存の `include` や `linter` はそのまま使えます。利用側の `pubspec.yaml` に `hiratsuka_lints` を追加する必要はありません。

| 解析に使う SDK | 導入方法 |
| --- | --- |
| Dart 3.13 以降（Flutter 3.47 以降） | Git またはローカルパス |
| Dart 3.11 ～ 3.12（Flutter 3.41 ～ 3.44 系） | ローカルパス |
| Dart 3.10 以前 | 1.0.0 は非対応 |

Analyzer Plugin 自体は Dart 3.10 から使えます。hiratsuka_lints 1.0.0 は [analyzer 14 系](https://pub.dev/packages/analyzer/versions) を使うため、Dart 3.11 以上が必要です。

### Git から読み込む

```yaml
plugins:
  hiratsuka_lints:
    git:
      url: https://github.com/yuseiHiratsuka/hiratsuka_lints.git
      ref: main
```

`ref: main` は最新のコードを参照します。利用するバージョンを固定するには、`ref` にコミット SHA を指定してください。

### ローカルパスから読み込む

利用側プロジェクトと同じ親ディレクトリに、このリポジトリを `hiratsuka_lints` という名前でチェックアウトした場合の設定です。
CI でも同じ配置にしてください。

```yaml
plugins:
  hiratsuka_lints:
    path: ../hiratsuka_lints
```

### 実行

設定を変更したら IDE の Dart Analysis Server を再起動してください。
Flutter プロジェクトでは次のコマンドで依存関係を更新し、解析します。

```bash
flutter pub get
dart analyze
```

`flutter analyze` でもプラグインが動作します。初回は解析サーバーがプラグインの依存関係を別途解決してコンパイルするため、時間がかかることがあります。

動作確認には、利用側の `lib/` 配下の通常の Dart ファイルに一時的に `const logo = 'assets/logo.png';` を追加してください。
`dart analyze` で `avoid_hardcoded_asset_path` の警告が出れば、プラグインが読み込まれています。確認後はこの行を削除してください。

## 特定のルールを無効化する

プロジェクト全体で無効にするルールだけを `diagnostics` に列挙します。`git` で導入した場合も、`git` と同じ階層に `diagnostics` を置きます。

```yaml
plugins:
  hiratsuka_lints:
    path: ../hiratsuka_lints
    diagnostics:
      avoid_hardcoded_color_style: false
      prefer_cached_network_image: false
```

ファイル全体の例外は先頭に、行単位の例外は対象行の直前に記載します。

```dart
// ignore_for_file: hiratsuka_lints/avoid_hardcoded_color_style

// 外部 SDK が Navigator を要求するため
// ignore: hiratsuka_lints/avoid_navigator_use
final route = Navigator.defaultRouteName;
```

## ルール一覧

すべての違反を警告（warning）として報告します。

| ルール | 検出内容 |
| --- | --- |
| `avoid_hardcoded_color_style` | `Color` / `TextStyle` の直接生成、`AppColors` のメンバー参照 |
| `unused_consumer_widget` | `ref` を使わない `ConsumerWidget`、`ref` も hook も使わない `HookConsumerWidget` |
| `avoid_widget_helper_methods` | Widget やそのコレクションを返すヘルパーメソッドとトップレベル関数 |
| `avoid_hardcoded_asset_path` | `'assets/images/logo.png'` のようなアセットパスの直書き |
| `avoid_navigator_use` | `Navigator.of(...)` / `Navigator.push(...)` などの直接使用 |
| `prefer_cached_network_image` | `Image.network(...)` / `NetworkImage(...)` の使用 |

`unused_consumer_widget` はすべてのファイルを対象にします。ほかの 5 ルールは `lib/gen/`、`*.g.dart`、`*.freezed.dart`、`test/` を除外します。
`avoid_hardcoded_color_style` はテーマ定義用の `lib/core/themes/` も除外します。

### `avoid_hardcoded_color_style`

Theme を経由せずに UI 側で色やテキストスタイルを直書きすると、テーマの一元管理が崩れます。
色や `TextStyle` は `lib/core/themes/` などで定義し、`Theme.of(context)` 経由で参照してください。

```dart
// NG
Container(color: Color(0xFFFF0000));
Container(color: AppColors.error);
Text('hello', style: TextStyle(fontSize: 14));

// OK
Container(color: Theme.of(context).colorScheme.error);
Text('hello', style: Theme.of(context).textTheme.bodyMedium);
```

### `unused_consumer_widget`

`ConsumerWidget` では `ref` を、`HookConsumerWidget` では `ref` と hook の両方を使わない場合に警告します。

```dart
// NG（ref も hook も未使用）
class MyWidget extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => const Text('hi');
}

// OK
class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const Text('hi');
}
```

判定は `build` メソッド本体の AST を走査し、`ref` 識別子の出現と `use<Capital>...()` 形式の呼び出しを検査します。

### `avoid_widget_helper_methods`

`Widget _buildXxx()` のようなプライベートメソッドは、独立した Widget クラスに切り出した方が `const` 化・再ビルド最適化・テスト容易性で有利です。

```dart
// NG
class Page extends StatelessWidget {
  @override
  Widget build(BuildContext context) => _header();

  Widget _header() => const Text('header');
}

// OK
class Page extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const _Header();
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) => const Text('header');
}
```

トップレベル関数と、`StatelessWidget` / `StatefulWidget` / `HookWidget` / `ConsumerWidget` / `HookConsumerWidget` / `State` / `ConsumerState` を直接継承したクラスのインスタンスメソッドが対象です。
戻り値が `Widget` / `PreferredSizeWidget`、またはそれらを要素とする `List` / `Iterable` / `Set` の場合に検出します。
`build` と `createState` メソッド、getter、setter、static メソッド、ローカル関数は除外します。

### `avoid_hardcoded_asset_path`

asset パスを文字列で書くとリネーム漏れや typo を検出できません。`flutter_gen_runner` が生成する `lib/gen/assets.gen.dart` の `Assets` クラスを使ってください。

```dart
// NG
Image.asset('assets/images/logo.png');

// OK
Image.asset(Assets.images.logo.path);
```

正規表現 `^assets/.+\.[a-zA-Z0-9]+$` にマッチする `SimpleStringLiteral` を検出します。

### `avoid_navigator_use`

画面遷移を [go_router](https://pub.dev/packages/go_router) に統一しているプロジェクト向けのルールです。
`Navigator` を直接使うとルーター側の履歴管理と二重管理になり、ディープリンクや戻る挙動が壊れる原因になります。
`context.go` / `context.push` / `context.pop` などの go_router の API を使ってください。

```dart
// NG
Navigator.of(context).pop();
Navigator.push(context, MaterialPageRoute(builder: (_) => const FooPage()));
Navigator.pushNamed(context, '/foo');
final route = Navigator.defaultRouteName;

// OK
context.pop();
context.push('/foo');
context.go('/foo');
```

`Navigator` を receiver とするメソッド呼び出し（`Navigator.of` / `Navigator.maybeOf` / `Navigator.push` など）と、`Navigator.defaultRouteName` のような静的フィールド参照を検出します。

### `prefer_cached_network_image`

ネットワーク画像のキャッシュ管理を統一するため、`Image.network` / `NetworkImage` の使用を検出します。
`cached_network_image` パッケージの `CachedNetworkImage` / `CachedNetworkImageProvider` を使ってください。

```dart
// NG
Image.network('https://example.com/foo.png');
DecorationImage(image: NetworkImage('https://example.com/foo.png'));

// OK
CachedNetworkImage(imageUrl: 'https://example.com/foo.png');
DecorationImage(image: CachedNetworkImageProvider('https://example.com/foo.png'));
```

`InstanceCreationExpression` の型名が `Image.network` または `NetworkImage` のものを検出します。

## 開発・テスト

```bash
dart pub get
dart analyze --fatal-infos
dart test
dart test integration_test
```

- `test/` では [analyzer_testing](https://pub.dev/packages/analyzer_testing) の `AnalysisRuleTest` を使い、検出位置と長さ、許可する書き方、除外パスを確認します。
- `integration_test/` では一時的な利用側パッケージを作り、実際に `dart analyze` を実行します。6 種類の警告が 1 件ずつ出ることと、行単位の除外が効くことを確認します。
- CI では Dart 3.11.0 と stable で両方のテストを実行します。Flutter SDK はプラグインの開発には不要です。

### 新しいルールを追加する

1. [avoid_navigator_use.dart](lib/src/rules/avoid_navigator_use.dart) を参考に、`lib/src/rules/` に `AnalysisRule` と `SimpleAstVisitor<void>` を実装します。
2. [lib/main.dart](lib/main.dart) の `register` で、既定で有効なルールを `registerWarningRule` に登録します。警告レベルは `LintCode` の `severity` に指定します。
3. `test/<rule_name>_test.dart` に検出・非検出のケースを追加し、[統合テスト](integration_test/plugin_test.dart) とルール一覧を更新します。

詳しくは Dart SDK の [ルール実装ガイド](https://github.com/dart-lang/sdk/blob/main/pkg/analysis_server_plugin/doc/writing_rules.md) と [テストガイド](https://github.com/dart-lang/sdk/blob/main/pkg/analysis_server_plugin/doc/testing_rules.md) を参照してください。

## ライセンス

[MIT License](LICENSE)
