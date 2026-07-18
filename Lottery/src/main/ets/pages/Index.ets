/**
 * @file Index页 - 备用页面（主入口为MainPage）
 * @author
 */
@ComponentV2
struct Index {
  build() {
    Column() {
      Text($r("app.string.app_title"))
        .fontSize($r("app.float.font_size_hero"))
        .fontWeight(FontWeight.Bold)
        .fontColor($r("app.color.color_accent"))
    }
    .width("100%")
    .height("100%")
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor($r("app.color.bg_primary"))
  }
}
