// 华夏手册 - 板块头部组件

@Component
export struct SectionHeader {
  @Prop title: string = ''
  @Prop showMore: boolean = true
  @Prop onMoreClick: () => void = () => {}

  build() {
    Row() {
      Text(this.title)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))

      Blank()

      if (this.showMore) {
        Text('更多 >')
          .fontSize(14)
          .fontColor($r('app.color.accent'))
          .onClick(() => this.onMoreClick())
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16, bottom: 8 })
  }
}
