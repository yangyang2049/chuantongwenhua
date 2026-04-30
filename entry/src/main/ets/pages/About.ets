// 华夏手册 - 关于页面

import router from '@ohos.router'

@Entry
@Component
struct About {
  build() {
    Column() {
      // 标题栏
      Row() {
        Text('<')
          .fontSize(22)
          .fontColor($r('app.color.text_primary'))
          .onClick(() => router.back())
          .padding({ right: 12 })

        Text('关于')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })

      Scroll() {
        Column() {
          // Logo区域
          Text('华夏手册')
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.accent'))
            .margin({ top: 40 })

          Text('V1.0.0')
            .fontSize(16)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 8 })

          // 简介
          Column() {
            Text('一本装在口袋里的华夏文化百科')
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
              .margin({ bottom: 8 })

            Text('以沉浸式交互让用户随手翻、轻松学、深度记，涵盖诗词、节气、习俗、礼仪、非遗、传统色六大板块。')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .lineHeight(24)
          }
          .width('100%')
          .padding(16)
          .borderRadius(12)
          .backgroundColor($r('app.color.surface'))
          .margin({ left: 16, right: 16, top: 24 })

          // 功能说明
          Column() {
            Text('功能特色')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .margin({ bottom: 12 })

            Text('\u2022 每日一卡：精选诗词、节气、传统色轮播')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .lineHeight(24)
            Text('\u2022 六大板块：诗词/节气/习俗/礼仪/非遗/传统色')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .lineHeight(24)
            Text('\u2022 沉浸阅读：逐字高亮、注释气泡、诗词赏析')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .lineHeight(24)
            Text('\u2022 节气转盘：旋转选择24节气')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .lineHeight(24)
            Text('\u2022 传统色卡：52种传统色浏览与复制')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .lineHeight(24)
            Text('\u2022 深色模式：护眼阅读体验')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .lineHeight(24)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .borderRadius(12)
          .backgroundColor($r('app.color.surface'))
          .margin({ left: 16, right: 16, top: 12 })

          // 技术信息
          Column() {
            Text('技术信息')
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))
              .margin({ bottom: 12 })

            Row() {
              Text('平台')
                .fontSize(14)
                .fontColor($r('app.color.text_secondary'))
                .layoutWeight(1)
              Text('HarmonyOS')
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
            }
            .margin({ top: 4 })

            Row() {
              Text('框架')
                .fontSize(14)
                .fontColor($r('app.color.text_secondary'))
                .layoutWeight(1)
              Text('ArkUI + ArkTS')
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
            }
            .margin({ top: 4 })

            Row() {
              Text('数据')
                .fontSize(14)
                .fontColor($r('app.color.text_secondary'))
                .layoutWeight(1)
              Text('本地JSON')
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
            }
            .margin({ top: 4 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)
          .borderRadius(12)
          .backgroundColor($r('app.color.surface'))
          .margin({ left: 16, right: 16, top: 12 })

          Blank().height(40)
        }
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }
}
