// 华夏手册 - 浏览历史页面

import { dataRepo } from '../viewmodel/DataRepository'
import { PreferencesUtil } from '../common/utils/PreferencesUtil'
import { CategoryType } from '../common/constants/Constants'
import router from '@ohos.router'

interface HistoryItem {
  id: string
  title: string
  subtitle: string
  category: CategoryType
}

@Entry
@Component
struct BrowseHistory {
  @State historyItems: HistoryItem[] = []

  async aboutToAppear() {
    const ids = await PreferencesUtil.getBrowseHistory()
    this.historyItems = dataRepo.getFavoriteItems(ids)
  }

  private getCategoryName(category: CategoryType): string {
    const names: Record<string, string> = {
      [CategoryType.POETRY]: '诗词',
      [CategoryType.SOLAR_TERM]: '节气',
      [CategoryType.CUSTOM]: '习俗',
      [CategoryType.ETIQUETTE]: '礼仪',
      [CategoryType.HERITAGE]: '非遗',
      [CategoryType.COLOR]: '传统色'
    }
    return names[category] || ''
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

        Text('浏览历史')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)

        if (this.historyItems.length > 0) {
          Text('清空')
            .fontSize(14)
            .fontColor($r('app.color.accent'))
            .onClick(async () => {
              await PreferencesUtil.putString('browse_history', '[]')
              this.historyItems = []
            })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })

      if (this.historyItems.length === 0) {
        Column() {
          Text('暂无浏览记录')
            .fontSize(16)
            .fontColor($r('app.color.text_tertiary'))
            .margin({ top: 80 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Center)
      } else {
        List() {
          ForEach(this.historyItems, (item: HistoryItem) => {
            ListItem() {
              Row() {
                Text(this.getCategoryName(item.category))
                  .fontSize(12)
                  .fontColor($r('app.color.accent'))
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  .borderRadius(8)
                  .backgroundColor($r('app.color.tag_bg'))
                  .margin({ right: 8 })

                Column() {
                  Text(item.title)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor($r('app.color.text_primary'))

                  Text(item.subtitle)
                    .fontSize(13)
                    .fontColor($r('app.color.text_secondary'))
                    .margin({ top: 4 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Text('>')
                  .fontSize(14)
                  .fontColor($r('app.color.text_tertiary'))
              }
              .width('100%')
              .padding(16)
              .borderRadius(12)
              .backgroundColor($r('app.color.surface'))
              .margin({ left: 16, right: 16, top: 4, bottom: 4 })
              .onClick(() => {
                this.navigateToDetail(item.category, item.id)
              })
            }
          }, (item: HistoryItem) => item.id)
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ top: 4 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  private navigateToDetail(category: CategoryType, id: string) {
    if (category === CategoryType.POETRY) {
      router.pushUrl({ url: 'pages/PoetryDetail', params: { id: id } })
    } else if (category === CategoryType.SOLAR_TERM) {
      router.pushUrl({ url: 'pages/SolarTermDetail', params: { id: id } })
    } else if (category === CategoryType.COLOR) {
      router.pushUrl({ url: 'pages/ColorPalette', params: { id: id } })
    } else {
      router.pushUrl({ url: 'pages/Detail', params: { id: id, categoryType: category } })
    }
  }
}
