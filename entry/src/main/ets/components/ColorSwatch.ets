// 华夏手册 - 色块组件

@Component
export struct ColorSwatch {
  @Prop colorName: string = ''
  @Prop hex: string = '#000000'
  @Prop size: number = 80
  @Prop onClick: () => void = () => {}
  @Prop onLongPress: () => void = () => {}

  build() {
    Column() {
      // 色块
      Row()
        .width(this.size)
        .height(this.size)
        .borderRadius(8)
        .backgroundColor(this.hex)

      // 色名
      Text(this.colorName)
        .fontSize(12)
        .fontColor($r('app.color.text_primary'))
        .margin({ top: 4 })
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      // 色值
      Text(this.hex)
        .fontSize(10)
        .fontColor($r('app.color.text_tertiary'))
    }
    .alignItems(HorizontalAlign.Center)
    .onClick(() => this.onClick())
    .gesture(
      LongPressGesture()
        .onAction(() => this.onLongPress())
    )
  }
}
