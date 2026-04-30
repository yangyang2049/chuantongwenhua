// 华夏手册 - 我的页面

import { dataRepo } from '../viewmodel/DataRepository'
import { PreferencesUtil, PREF_KEYS } from '../common/utils/PreferencesUtil'
import { CategoryType } from '../common/constants/Constants'
import router from '@ohos.router'
import { ConfigurationConstant } from '@kit.AbilityKit'

interface FavoriteItem {
  id: string
  title: string
  subtitle: string
  category: CategoryType
}

@Entry
@Component
struct Profile {
  @State favorites: FavoriteItem[] = []
  @State browseHistory: string[] = []
  @State isDark: boolean = false

  async aboutToAppear() {
    await this.loadFavorites()
    this.browseHistory = await PreferencesUtil.getBrowseHistory()
    this.isDark = await PreferencesUtil.getBoolean(PREF_KEYS.DARK_MODE, false)
  }

  private async loadFavorites() {
    const ids = await PreferencesUtil.getFavorites()
    this.favorites = dataRepo.getFavoriteItems(ids)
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
      // 头部
      Row() {
        Column() {
          Text('华夏手册')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))

          Text('口袋里的华夏文化百科')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: 4 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
      .padding(16)

      // 功能列表
      List() {
        // 收藏夹
        ListItem() {
          Row() {
            Text('📚')
              .fontSize(22)
              .margin({ right: 12 })

            Text('收藏夹')
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)

            Text(`${this.favorites.length}项`)
              .fontSize(14)
              .fontColor($r('app.color.text_tertiary'))
              .margin({ right: 4 })

            Text('>')
              .fontSize(14)
              .fontColor($r('app.color.text_tertiary'))
          }
          .width('100%')
          .padding(16)
          .borderRadius(12)
          .backgroundColor($r('app.color.surface'))
          .onClick(() => {
            // 展开收藏夹
          })
        }

        // 浏览历史
        ListItem() {
          Row() {
            Text('🕐')
              .fontSize(22)
              .margin({ right: 12 })

            Text('浏览历史')
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)

            Text(`${this.browseHistory.length}条`)
              .fontSize(14)
              .fontColor($r('app.color.text_tertiary'))
              .margin({ right: 4 })

            Text('>')
              .fontSize(14)
              .fontColor($r('app.color.text_tertiary'))
          }
          .width('100%')
          .padding(16)
          .borderRadius(12)
          .backgroundColor($r('app.color.surface'))
        }

        // 暗黑模式
        ListItem() {
          Row() {
            Text('🌙')
              .fontSize(22)
              .margin({ right: 12 })

            Text('暗黑模式')
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)

            Toggle({ type: ToggleType.Switch, isOn: this.isDark })
              .onChange((isOn: boolean) => {
                this.isDark = isOn
                AppStorage.setOrCreate('isDarkMode', isOn)
                PreferencesUtil.putBoolean(PREF_KEYS.DARK_MODE, isOn)
                const context = getContext(this)
                const colorMode = isOn ? ConfigurationConstant.ColorMode.COLOR_MODE_DARK :
                  ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT
                context.getApplicationContext().setColorMode(colorMode)
              })
          }
          .width('100%')
          .padding(16)
          .borderRadius(12)
          .backgroundColor($r('app.color.surface'))
        }

        // 设置
        ListItem() {
          Row() {
            Text('⚙️')
              .fontSize(22)
              .margin({ right: 12 })

            Text('设置')
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)

            Text('>')
              .fontSize(14)
              .fontColor($r('app.color.text_tertiary'))
          }
          .width('100%')
          .padding(16)
          .borderRadius(12)
          .backgroundColor($r('app.color.surface'))
          .onClick(() => {
            router.pushUrl({ url: 'pages/Settings' })
          })
        }

        // 关于
        ListItem() {
          Row() {
            Text('ℹ️')
              .fontSize(22)
              .margin({ right: 12 })

            Text('关于华夏手册')
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)

            Text('V1.0')
              .fontSize(14)
              .fontColor($r('app.color.text_tertiary'))
              .margin({ right: 4 })

            Text('>')
              .fontSize(14)
              .fontColor($r('app.color.text_tertiary'))
          }
          .width('100%')
          .padding(16)
          .borderRadius(12)
          .backgroundColor($r('app.color.surface'))
        }
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 16, right: 16, top: 8 })

      // 收藏夹展开区域
      if (this.favorites.length > 0) {
        Column() {
          Text('收藏内容')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .margin({ bottom: 8 })

          ForEach(this.favorites.slice(0, 5), (item: FavoriteItem) => {
            Row() {
              Text(this.getCategoryName(item.category))
                .fontSize(12)
                .fontColor($r('app.color.accent'))
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .borderRadius(8)
                .backgroundColor($r('app.color.tag_bg'))
                .margin({ right: 8 })

              Text(item.title)
                .fontSize(15)
                .fontColor($r('app.color.text_primary'))
                .layoutWeight(1)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              Text(item.subtitle)
                .fontSize(13)
                .fontColor($r('app.color.text_tertiary'))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .width('100%')
            .padding(12)
            .margin({ top: 4 })
            .onClick(() => {
              this.navigateToDetail(item.category, item.id)
            })
          }, (item: FavoriteItem) => item.id)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(16)
        .borderRadius(12)
        .backgroundColor($r('app.color.surface'))
        .margin({ left: 16, right: 16, top: 8 })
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