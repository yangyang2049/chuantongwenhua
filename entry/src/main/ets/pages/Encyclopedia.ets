// 华夏手册 - 文化百科页

import { dataRepo } from '../viewmodel/DataRepository'
import { CategoryType, CATEGORIES } from '../common/constants/Constants'
import router from '@ohos.router'

@Entry
@Component
struct Encyclopedia {
  @State selectedCategory: number = 0

  build() {
    Column() {
      // 标题
      Text('文化百科')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .padding({ left: 16, top: 12, bottom: 8 })

      // 分类Tab
      Tabs() {
        ForEach(CATEGORIES, (cat: typeof CATEGORIES[0], index: number) => {
          TabContent() {
            this.CategoryContent(cat.type)
          }
          .tabBar(cat.name)
        }, (cat: typeof CATEGORIES[0]) => cat.type)
      }
      .layoutWeight(1)
      .barMode(BarMode.Scrollable)
      .onChange((index: number) => {
        this.selectedCategory = index
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  @Builder
  CategoryContent(type: CategoryType) {
    List() {
      if (type === CategoryType.POETRY) {
        this.PoetryList()
      } else if (type === CategoryType.SOLAR_TERM) {
        this.SolarTermList()
      } else if (type === CategoryType.CUSTOM) {
        this.CustomList()
      } else if (type === CategoryType.ETIQUETTE) {
        this.EtiquetteList()
      } else if (type === CategoryType.HERITAGE) {
        this.HeritageList()
      } else if (type === CategoryType.COLOR) {
        this.ColorList()
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  PoetryList() {
    const poetryList = dataRepo.getPoetryList()
    ForEach(poetryList, (poem: typeof poetryList[0]) => {
      ListItem() {
        Row() {
          Column() {
            Text(poem.title)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))

            Text(`${poem.dynasty} · ${poem.author}`)
              .fontSize(13)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })

            Text(poem.content[0] || '')
              .fontSize(13)
              .fontColor($r('app.color.text_tertiary'))
              .margin({ top: 4 })
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .margin({ left: 16, right: 16, top: 4, bottom: 4 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/PoetryDetail', params: { id: poem.id } })
        })
      }
    }, (poem: typeof poetryList[0]) => poem.id)
  }

  @Builder
  SolarTermList() {
    const terms = dataRepo.getSolarTermList()
    ForEach(terms, (term: typeof terms[0]) => {
      ListItem() {
        Row() {
          Column() {
            Text(term.name)
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.accent'))

            Text(term.date)
              .fontSize(13)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })

            Text(term.threePeriods[0] || '')
              .fontSize(13)
              .fontColor($r('app.color.text_tertiary'))
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .margin({ left: 16, right: 16, top: 4, bottom: 4 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/SolarTermDetail', params: { id: term.id } })
        })
      }
    }, (term: typeof terms[0]) => term.id)
  }

  @Builder
  CustomList() {
    const customs = dataRepo.getCustomList()
    ForEach(customs, (item: typeof customs[0]) => {
      ListItem() {
        Row() {
          Column() {
            Text(item.name)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))

            Text(item.category)
              .fontSize(13)
              .fontColor($r('app.color.accent'))
              .margin({ top: 4 })

            Text(item.description)
              .fontSize(13)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .margin({ left: 16, right: 16, top: 4, bottom: 4 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/Detail', params: { id: item.id, categoryType: CategoryType.CUSTOM } })
        })
      }
    }, (item: typeof customs[0]) => item.id)
  }

  @Builder
  EtiquetteList() {
    const list = dataRepo.getEtiquetteList()
    ForEach(list, (item: typeof list[0]) => {
      ListItem() {
        Row() {
          Column() {
            Text(item.name)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))

            Text(item.category)
              .fontSize(13)
              .fontColor($r('app.color.accent'))
              .margin({ top: 4 })

            Text(item.description)
              .fontSize(13)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .margin({ left: 16, right: 16, top: 4, bottom: 4 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/Detail', params: { id: item.id, categoryType: CategoryType.ETIQUETTE } })
        })
      }
    }, (item: typeof list[0]) => item.id)
  }

  @Builder
  HeritageList() {
    const list = dataRepo.getHeritageList()
    ForEach(list, (item: typeof list[0]) => {
      ListItem() {
        Row() {
          Column() {
            Text(item.name)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))

            Text(`${item.category} · ${item.level}`)
              .fontSize(13)
              .fontColor($r('app.color.accent'))
              .margin({ top: 4 })

            Text(item.description)
              .fontSize(13)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')
        .padding(16)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(12)
        .margin({ left: 16, right: 16, top: 4, bottom: 4 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/Detail', params: { id: item.id, categoryType: CategoryType.HERITAGE } })
        })
      }
    }, (item: typeof list[0]) => item.id)
  }

  @Builder
  ColorList() {
    const colors = dataRepo.getColorList()
    // 按色系分组
    Flex({ wrap: FlexWrap.Wrap }) {
      ForEach(colors, (color: typeof colors[0]) => {
        Column() {
          Row()
            .width(60)
            .height(60)
            .borderRadius(8)
            .backgroundColor(color.hex)

          Text(color.name)
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .margin({ top: 4 })

          Text(color.hex)
            .fontSize(10)
            .fontColor($r('app.color.text_tertiary'))
        }
        .width(80)
        .alignItems(HorizontalAlign.Center)
        .margin({ left: 8, right: 8, bottom: 16 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/ColorPalette', params: { id: color.id } })
        })
      }, (color: typeof colors[0]) => color.id)
    }
    .padding(16)
  }
}
