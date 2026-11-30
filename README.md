# GitHubSearchTCA
同じ GitHub 検索仕様を **UIKit + RxSwift**、**UIKit + Combine**、**SwiftUI + Observation**、**SwiftUI + TCA** で書き分けた、アーキテクチャ比較・検証用のサンプルです。  
- UIKit + RxSwift 版: [GitHubSearchRxSwift](https://github.com/mickey-wt-pkmn/GitHubSearchRxSwift)  
- UIKit + Combine 版: [GitHubSearchUIKit](https://github.com/mickey-wt-pkmn/GitHubSearchUIKit)  
- SwiftUI + Observation 版: [GitHubSearchSwiftUI](https://github.com/mickey-wt-pkmn/GitHubSearchSwiftUI)

画面の状態管理・イベント制御は **The Composable Architecture(TCA)**、通信は async / await で実装しています。

## 動作
検索欄で文字を入力し、キーボードの検索ボタンで検索します。入力のたびには検索しません。

## 構成
- `SearchFeature`(`@Reducer`)で `State`(`@ObservableState`)と `Action`(`BindableAction`)を定義しています
- 画面は `store.viewState`(`idle` / `loading` / `success` / `failure`)を読んで表示を切り替えます
- 検索通信は `Effect.run` で実行し、`.cancellable(id: CancelID.search, cancelInFlight: true)` で再検索時に直前の通信をキャンセルします
- `SearchFeatureTests` では `TestStore` と Swift Testing(`@Test` / `#expect`)を用いて空文字・成功・失敗のテストを実装しています
- GitHub の未認証 Search API には回数制限(1分あたり10回)があります

## 動作環境
- Xcode 27.2 / iOS 27.2