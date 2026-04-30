// 华夏手册 - 搜索页

import { dataRepo } from '../viewmodel/DataRepository'
import { CategoryType } from '../common/constants/Constants'
import { PreferencesUtil } from '../common/utils/PreferencesUtil'
import router from '@ohos.router'

interface SearchResult {
  id: string
  title: string
  subtitle: string
  category: CategoryType
  extra?: string
}

@Entry
@Component
struct Search {
  @State searchKeyword: string = ''
  @State searchResults: SearchResult[] = []
  @State searchHistory: string[] = []

  aboutToAppear() {
    this.loadHistory()
  }

  private async loadHistory() {
    this.searchHistory = await PreferencesUtil.getSearchHistory()
  }

  private async doSearch() {
    if (!this.searchKeyword.trim()) {
      this.searchResults = []
      return
    }
    this.searchResults = dataRepo.searchAll(this.searchKeyword)
    await PreferencesUtil.addSearchHistory(this.searchKeyword.trim())
    this.searchHistory = await PreferencesUtil.getSearchHistory()
  }

  private async clearHistory() {
    await PreferencesUtil.clearSearchHistory()
    this.searchHistory = []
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
      // 搜索输入
      Row() {
        TextInput({ placeholder: '搜索诗词、节气、习俗…', text: this.searchKeyword })
          .layoutWeight(1)
          .height(40)
          .fontSize(15)
          .borderRadius(20)
          .backgroundColor($r('app.color.search_bg'))
          .placeholderColor($r('app.color.text_tertiary'))
          .fontColor($r('app.color.text_primary'))
          .onChange((value: string) => {
            this.searchKeyword = value
            this.doSearch()
          })
          .onSubmit(() => {
            this.doSearch()
          })
      }
      .padding({ left: 16, right: 16, top: 12 })

      // 热门搜索
      if (this.searchKeyword.length === 0) {
        // 搜索历史
        if (this.searchHistory.length > 0) {
          Column() {
            Row() {
              Text('搜索历史')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .layoutWeight(1)

              Text('清空')
                .fontSize(14)
                .fontColor($r('app.color.text_tertiary'))
                .onClick(() => {
                  this.clearHistory()
                })
            }
            .width('100%')
            .padding({ left: 16, top: 16, bottom: 8 })

            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.searchHistory, (keyword: string) => {
                Text(keyword)
                  .fontSize(14)
                  .fontColor($r('app.color.text_secondary'))
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .borderRadius(16)
                  .backgroundColor($r('app.color.search_bg'))
                  .margin({ right: 8, bottom: 8 })
                  .onClick(() => {
                    this.searchKeyword = keyword
                    this.doSearch()
                  })
              }, (keyword: string, index: number) => `${keyword}_${index}`)
            }
            .padding({ left: 16, right: 16 })
          }
        }

        Column() {
          Text('热门搜索')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .width('100%')
            .padding({ left: 16, top: 16, bottom: 8 })

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(['春', '李白', '清明', '端午', '立春', '朱砂', '昆曲', '茶道', '中秋', '冬至'], (tag: string) => {
              Text(tag)
                .fontSize(14)
                .fontColor($r('app.color.text_secondary'))
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .borderRadius(16)
                .backgroundColor($r('app.color.search_bg'))
                .margin({ right: 8, bottom: 8 })
                .onClick(() => {
                  this.searchKeyword = tag
                  this.doSearch()
                })
            }, (tag: string) => tag)
          }
          .padding({ left: 16, right: 16 })
        }
      }

      // 搜索结果
      if (this.searchResults.length > 0) {
        Tabs() {
          TabContent() {
            this.ResultList(this.searchResults)
          }
          .tabBar('全部')

          TabContent() {
            this.ResultList(this.searchResults.filter(r => r.category === CategoryType.POETRY))
          }
          .tabBar('诗词')

          TabContent() {
            this.ResultList(this.searchResults.filter(r => r.category === CategoryType.SOLAR_TERM))
          }
          .tabBar('节气')

          TabContent() {
            this.ResultList(this.searchResults.filter(r =>
              r.category === CategoryType.CUSTOM || r.category === CategoryType.ETIQUETTE))
          }
          .tabBar('习俗礼仪')

          TabContent() {
            this.ResultList(this.searchResults.filter(r => r.category === CategoryType.HERITAGE))
          }
          .tabBar('非遗')

          TabContent() {
            this.ResultList(this.searchResults.filter(r => r.category === CategoryType.COLOR))
          }
          .tabBar('传统色')
        }
        .layoutWeight(1)
        .barMode(BarMode.Scrollable)
      } else if (this.searchKeyword.length > 0) {
        Column() {
          Text('未找到相关内容')
            .fontSize(15)
            .fontColor($r('app.color.text_tertiary'))
            .margin({ top: 60 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  @Builder
  ResultList(results: SearchResult[]) {
    List() {
      ForEach(results, (item: SearchResult) => {
        ListItem() {
          Row() {
            Column() {
              Text(item.title)
                .fontSize(16)
                .fontColor($r('app.color.text_primary'))
                .fontWeight(FontWeight.Medium)

              Text(item.subtitle)
                .fontSize(13)
                .fontColor($r('app.color.text_secondary'))
                .margin({ top: 4 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Text(this.getCategoryName(item.category))
              .fontSize(12)
              .fontColor($r('app.color.accent'))
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(8)
              .backgroundColor('rgba(192,72,81,0.1)')
          }
          .width('100%')
          .padding(16)
          .backgroundColor($r('app.color.surface'))
          .borderRadius(8)
          .margin({ left: 16, right: 16, top: 4, bottom: 4 })
          .onClick(() => {
            this.navigateToDetail(item.category, item.id)
          })
        }
      }, (item: SearchResult) => item.id)
    }
    .width('100%')
    .height('100%')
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