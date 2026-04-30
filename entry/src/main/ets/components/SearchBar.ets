// 华夏手册 - 搜索栏组件

@Component
export struct SearchBar {
  @Prop hint: string = '搜索诗词、节气、习俗…'
  @State searchText: string = ''
  @Prop onSearch: (keyword: string) => void = () => {}
  @Prop onClick: () => void = () => {}

  build() {
    Row() {
      Text('🔍')
        .fontSize(16)
        .margin({ right: 8 })

      TextInput({ placeholder: this.hint, text: this.searchText })
        .layoutWeight(1)
        .height(36)
        .fontSize(14)
        .backgroundColor(Color.Transparent)
        .placeholderColor($r('app.color.text_tertiary'))
        .fontColor($r('app.color.text_primary'))
        .onChange((value: string) => {
          this.searchText = value
        })
        .onSubmit(() => {
          this.onSearch(this.searchText)
        })

      if (this.searchText.length > 0) {
        Text('✕')
          .fontSize(16)
          .fontColor($r('app.color.text_tertiary'))
          .margin({ left: 8 })
          .onClick(() => {
            this.searchText = ''
          })
      }
    }
    .width('100%')
    .height(44)
    .padding({ left: 12, right: 12 })
    .borderRadius(22)
    .backgroundColor($r('app.color.search_bg'))
    .onClick(() => this.onClick())
  }
}
