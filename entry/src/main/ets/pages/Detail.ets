// 华夏手册 - 通用详情页（习俗/礼仪/非遗）

import { dataRepo } from '../viewmodel/DataRepository'
import { CategoryType } from '../common/constants/Constants'
import { PreferencesUtil } from '../common/utils/PreferencesUtil'
import router from '@ohos.router'

interface DetailParams {
  id: string
  categoryType: string
}

@Entry
@Component
struct Detail {
  @State itemId: string = ''
  @State categoryType: string = ''
  @State title: string = ''
  @State subtitle: string = ''
  @State description: string = ''
  @State details: string = ''
  @State steps: string[] = []
  @State isFavorite: boolean = false

  aboutToAppear() {
    const params = router.getParams() as DetailParams
    if (params) {
      this.itemId = params.id || ''
      this.categoryType = params.categoryType || ''
      this.loadDetail()
      this.checkFavorite()
      PreferencesUtil.addBrowseHistory(this.itemId)
    }
  }

  private loadDetail() {
    switch (this.categoryType) {
      case CategoryType.CUSTOM: {
        const item = dataRepo.getCustomById(this.itemId)
        if (item) {
          this.title = item.name
          this.subtitle = item.category
          this.description = item.description
          this.details = item.details || ''
          this.steps = item.steps || []
        }
        break
      }
      case CategoryType.ETIQUETTE: {
        const item = dataRepo.getEtiquetteById(this.itemId)
        if (item) {
          this.title = item.name
          this.subtitle = item.category
          this.description = item.description
          this.details = item.details || ''
          this.steps = item.steps || []
        }
        break
      }
      case CategoryType.HERITAGE: {
        const item = dataRepo.getHeritageById(this.itemId)
        if (item) {
          this.title = item.name
          this.subtitle = `${item.category} · ${item.level}`
          this.description = item.description
          this.details = `技艺特征：${item.features || '暂无'}\n\n代表性传承人：${item.inheritor || '暂无'}\n\n保护现状：${item.status || '暂无'}`
          this.steps = []
        }
        break
      }
    }
  }

  private async checkFavorite() {
    this.isFavorite = await PreferencesUtil.isFavorite(this.itemId)
  }

  private async toggleFavorite() {
    this.isFavorite = await PreferencesUtil.toggleFavorite(this.itemId)
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Text('<')
          .fontSize(22)
          .fontColor($r('app.color.text_primary'))
          .onClick(() => router.back())
          .padding({ right: 12 })

        Text(this.title)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(this.isFavorite ? '❤️' : '🤍')
          .fontSize(22)
          .onClick(() => this.toggleFavorite())
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })

      // 内容
      Scroll() {
        Column() {
          // 标题区域
          Column() {
            Text(this.title)
              .fontSize(26)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))

            Text(this.subtitle)
              .fontSize(14)
              .fontColor($r('app.color.accent'))
              .margin({ top: 8 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(16)

          // 描述
          Text(this.description)
            .fontSize(15)
            .fontColor($r('app.color.text_primary'))
            .lineHeight(26)
            .padding({ left: 16, right: 16 })
            .width('100%')

          // 详细说明
          if (this.details) {
            Column() {
              Text('详细说明')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .margin({ bottom: 8 })

              Text(this.details)
                .fontSize(15)
                .fontColor($r('app.color.text_secondary'))
                .lineHeight(26)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding(16)
            .borderRadius(12)
            .backgroundColor($r('app.color.surface'))
            .margin({ left: 16, right: 16, top: 8 })
          }

          // 步骤
          if (this.steps.length > 0) {
            Column() {
              Text('步骤')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .margin({ bottom: 12 })

              ForEach(this.steps, (step: string, index: number) => {
                Row() {
                  Text(`${index + 1}`)
                    .fontSize(14)
                    .fontColor(Color.White)
                    .width(24)
                    .height(24)
                    .borderRadius(12)
                    .backgroundColor($r('app.color.accent'))
                    .textAlign(TextAlign.Center)
                    .margin({ right: 12 })

                  Text(step)
                    .fontSize(15)
                    .fontColor($r('app.color.text_primary'))
                    .layoutWeight(1)
                    .lineHeight(24)
                }
                .width('100%')
                .margin({ top: 8 })
              }, (_: string, index: number) => `${index}`)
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
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }
}
