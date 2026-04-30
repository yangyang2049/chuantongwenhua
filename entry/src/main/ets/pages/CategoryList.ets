// 华夏手册 - 分类列表页

import { dataRepo } from '../viewmodel/DataRepository'
import { CategoryType } from '../common/constants/Constants'
import { CardAnimConfig } from '../common/utils/CardAnimConfig'
import router from '@ohos.router'

interface CategoryListParams {
  categoryType: string
  title: string
}

@Entry
@Component
struct CategoryList {
  @State categoryType: string = ''
  @State title: string = ''
  @State filterTag: string = ''
  @State items: Array<Record<string, string>> = []
  @State itemScale: number = 1.0

  aboutToAppear() {
    const params = router.getParams() as CategoryListParams
    if (params) {
      this.categoryType = params.categoryType || ''
      this.title = params.title || ''
      this.loadItems()
    }
  }

  private loadItems() {
    switch (this.categoryType) {
      case CategoryType.POETRY:
        this.items = dataRepo.getPoetryList().map(p => ({
          id: p.id, title: p.title, subtitle: `${p.dynasty} · ${p.author}`,
          extra: p.content[0] || '', category: CategoryType.POETRY
        }))
        break
      case CategoryType.SOLAR_TERM:
        this.items = dataRepo.getSolarTermList().map(s => ({
          id: s.id, title: s.name, subtitle: s.date,
          extra: s.threePeriods[0] || '', category: CategoryType.SOLAR_TERM
        }))
        break
      case CategoryType.CUSTOM:
        this.items = dataRepo.getCustomList().map(c => ({
          id: c.id, title: c.name, subtitle: c.category,
          extra: c.description, category: CategoryType.CUSTOM
        }))
        break
      case CategoryType.ETIQUETTE:
        this.items = dataRepo.getEtiquetteList().map(e => ({
          id: e.id, title: e.name, subtitle: e.category,
          extra: e.description, category: CategoryType.ETIQUETTE
        }))
        break
      case CategoryType.HERITAGE:
        this.items = dataRepo.getHeritageList().map(h => ({
          id: h.id, title: h.name, subtitle: `${h.category} · ${h.level}`,
          extra: h.description, category: CategoryType.HERITAGE
        }))
        break
      case CategoryType.COLOR:
        this.items = dataRepo.getColorList().map(c => ({
          id: c.id, title: c.name, subtitle: `${c.hex} · ${c.category}`,
          extra: c.hex, category: CategoryType.COLOR
        }))
        break
    }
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
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })

      // 列表
      List() {
        ForEach(this.items, (item: Record<string, string>) => {
          ListItem() {
            Row() {
              // 传统色特殊处理 - 显示色块
              if (this.categoryType === CategoryType.COLOR && item.extra) {
                Row()
                  .width(48)
                  .height(48)
                  .borderRadius(8)
                  .backgroundColor(item.extra)
                  .margin({ right: 12 })
              }

              Column() {
                Text(item.title)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))

                Text(item.subtitle)
                  .fontSize(13)
                  .fontColor($r('app.color.text_secondary'))
                  .margin({ top: 4 })

                if (item.extra && this.categoryType !== CategoryType.COLOR) {
                  Text(item.extra)
                    .fontSize(13)
                    .fontColor($r('app.color.text_tertiary'))
                    .margin({ top: 2 })
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Text('>')
                .fontSize(14)
                .fontColor($r('app.color.text_tertiary'))
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(12)
            .margin({ left: 16, right: 16, top: 4, bottom: 4 })
            .scale({ x: this.itemScale, y: this.itemScale })
            .onClick(() => {
              animateTo({ duration: 120, curve: Curve.Sharp }, () => {
                this.itemScale = CardAnimConfig.SCALE_PRESSED
              })
              setTimeout(() => {
                animateTo({ duration: 200, curve: Curve.Friction }, () => {
                  this.itemScale = CardAnimConfig.SCALE_NORMAL
                })
              }, 120)
              this.navigateToDetail(item.category, item.id)
            })
          }
        }, (item: Record<string, string>) => item.id)
      }
      .layoutWeight(1)
      .padding({ top: 4 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  private navigateToDetail(category: string, id: string) {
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
