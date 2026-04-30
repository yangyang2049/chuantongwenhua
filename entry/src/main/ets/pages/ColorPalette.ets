// 华夏手册 - 传统色页面（色卡浏览+色值复制）

import { dataRepo } from '../viewmodel/DataRepository'
import { TraditionalColor } from '../model/TraditionalColor'
import { COLOR_CATEGORIES } from '../common/constants/Constants'
import { PreferencesUtil } from '../common/utils/PreferencesUtil'
import { CardAnimConfig } from '../common/utils/CardAnimConfig'
import router from '@ohos.router'
import { pasteboard } from '@kit.BasicServicesKit'

@Entry
@Component
struct ColorPalette {
  @State selectedCategory: string = ''
  @State colorList: TraditionalColor[] = []
  @State selectedColor: TraditionalColor | null = null
  @State showDetail: boolean = false
  @State isFavorite: boolean = false
  @State copiedMsg: string = ''
  @State colorCardScale: number = 1.0

  aboutToAppear() {
    const params = router.getParams() as Record<string, string>
    this.colorList = dataRepo.getColorList()
    if (params && params.id) {
      const color = dataRepo.getColorById(params.id)
      if (color) {
        this.selectedColor = color
        this.showDetail = true
        this.checkFavorite(params.id)
      }
    }
  }

  private async checkFavorite(id: string) {
    this.isFavorite = await PreferencesUtil.isFavorite(id)
  }

  private async toggleFavorite() {
    if (this.selectedColor) {
      this.isFavorite = await PreferencesUtil.toggleFavorite(this.selectedColor.id)
    }
  }

  private copyToClipboard(text: string) {
    try {
      const pasteboardData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, text)
      const systemPasteboard = pasteboard.getSystemPasteboard()
      systemPasteboard.setData(pasteboardData)
      this.copiedMsg = '已复制'
      setTimeout(() => { this.copiedMsg = '' }, 1500)
    } catch (err) {
      console.error('Copy failed: ' + JSON.stringify(err))
    }
  }

  private filterByCategory(category: string) {
    this.selectedCategory = category
    if (category) {
      this.colorList = dataRepo.getColorsByCategory(category)
    } else {
      this.colorList = dataRepo.getColorList()
    }
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        if (this.showDetail) {
          Text('<')
            .fontSize(22)
            .fontColor($r('app.color.text_primary'))
            .onClick(() => {
              this.showDetail = false
              this.selectedColor = null
            })
            .padding({ right: 12 })
        }

        Text('传统色')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)

        if (this.showDetail && this.selectedColor) {
          Text(this.isFavorite ? '❤️' : '🤍')
            .fontSize(22)
            .onClick(() => this.toggleFavorite())
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })

      // 色系筛选
      if (!this.showDetail) {
        Scroll() {
          Row() {
            Text('全部')
              .fontSize(14)
              .fontColor(this.selectedCategory === '' ? $r('app.color.accent') : $r('app.color.text_secondary'))
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .borderRadius(16)
              .backgroundColor(this.selectedCategory === '' ? $r('app.color.tag_bg') : Color.Transparent)
              .onClick(() => this.filterByCategory(''))

            ForEach(COLOR_CATEGORIES, (cat: string) => {
              Text(cat)
                .fontSize(14)
                .fontColor(this.selectedCategory === cat ? $r('app.color.accent') : $r('app.color.text_secondary'))
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .borderRadius(16)
                .backgroundColor(this.selectedCategory === cat ? $r('app.color.tag_bg') : Color.Transparent)
                .margin({ left: 8 })
                .onClick(() => this.filterByCategory(cat))
            }, (cat: string) => cat)
          }
          .padding({ left: 16, right: 16 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
      }

      // 色卡网格 / 详情
      if (this.showDetail && this.selectedColor) {
        this.ColorDetailView()
      } else {
        this.ColorGrid()
      }

      // 复制提示
      if (this.copiedMsg) {
        Text(this.copiedMsg)
          .fontSize(14)
          .fontColor(Color.White)
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .borderRadius(20)
          .backgroundColor($r('app.color.toast_bg'))
          .position({ x: '50%', y: '80%' })
          .translate({ x: '-50%' })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  @Builder
  ColorGrid() {
    // 瀑布流色卡
    Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
      ForEach(this.colorList, (color: TraditionalColor) => {
        Column() {
          // 大色块
          Row()
            .width('100%')
            .height(100)
            .borderRadius({ topLeft: 8, topRight: 8 })
            .backgroundColor(color.hex)

          // 信息
          Column() {
            Text(color.name)
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))

            Text(color.hex)
              .fontSize(12)
              .fontColor($r('app.color.text_tertiary'))
              .margin({ top: 2 })
          }
          .padding(8)
          .alignItems(HorizontalAlign.Start)
        }
        .width('47%')
        .margin({ left: '2%', bottom: 12 })
        .borderRadius(8)
        .backgroundColor($r('app.color.surface'))
        .shadow({ radius: 2, color: 'rgba(0,0,0,0.06)', offsetY: 2 })
        .scale({ x: this.colorCardScale, y: this.colorCardScale })
        .onClick(() => {
          animateTo({ duration: 120, curve: Curve.Sharp }, () => {
            this.colorCardScale = CardAnimConfig.SCALE_PRESSED
          })
          setTimeout(() => {
            animateTo({ duration: 200, curve: Curve.Friction }, () => {
              this.colorCardScale = CardAnimConfig.SCALE_NORMAL
            })
          }, 120)
          this.selectedColor = color
          this.showDetail = true
          this.checkFavorite(color.id)
        })
        .gesture(
          LongPressGesture()
            .onAction(() => {
              this.copyToClipboard(color.hex)
            })
        )
      }, (color: TraditionalColor) => color.id)
    }
    .padding({ left: 8, right: 8, top: 12 })
    .layoutWeight(1)
  }

  @Builder
  ColorDetailView() {
    Scroll() {
      Column() {
        // 大色块
        Row()
          .width('100%')
          .height(200)
          .borderRadius(12)
          .backgroundColor(this.selectedColor!.hex)
          .margin({ left: 16, right: 16 })

        // 色名
        Text(this.selectedColor!.name)
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ top: 20 })

        // 色值
        Row() {
          // HEX
          Column() {
            Text('HEX')
              .fontSize(12)
              .fontColor($r('app.color.text_tertiary'))
            Text(this.selectedColor!.hex)
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
              .margin({ top: 4 })
          }
          .padding(12)
          .borderRadius(8)
          .backgroundColor($r('app.color.surface'))
          .onClick(() => this.copyToClipboard(this.selectedColor!.hex))

          // RGB
          Column() {
            Text('RGB')
              .fontSize(12)
              .fontColor($r('app.color.text_tertiary'))
            Text(this.selectedColor!.rgb)
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
              .margin({ top: 4 })
          }
          .padding(12)
          .borderRadius(8)
          .backgroundColor($r('app.color.surface'))
          .margin({ left: 12 })
          .onClick(() => this.copyToClipboard(this.selectedColor!.rgb))
        }
        .margin({ top: 16 })

        // 出处
        if (this.selectedColor!.origin) {
          Column() {
            Text('名称出处')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .margin({ bottom: 8 })

            Text(this.selectedColor!.origin!)
              .fontSize(15)
              .fontColor($r('app.color.text_secondary'))
              .lineHeight(24)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .borderRadius(12)
          .backgroundColor($r('app.color.surface'))
          .margin({ left: 16, right: 16, top: 16 })
        }

        // 文化寓意
        if (this.selectedColor!.meaning) {
          Column() {
            Text('文化寓意')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .margin({ bottom: 8 })

            Text(this.selectedColor!.meaning!)
              .fontSize(15)
              .fontColor($r('app.color.text_secondary'))
              .lineHeight(24)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .borderRadius(12)
          .backgroundColor($r('app.color.surface'))
          .margin({ left: 16, right: 16, top: 12 })
        }

        Blank().height(40)
      }
      .alignItems(HorizontalAlign.Center)
      .padding({ top: 16 })
    }
    .layoutWeight(1)
  }
}
