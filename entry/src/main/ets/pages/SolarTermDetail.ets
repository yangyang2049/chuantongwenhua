// 华夏手册 - 节气详情页（环形选择器+三候+习俗饮食+关联诗词）

import { dataRepo } from '../viewmodel/DataRepository'
import { SolarTerm } from '../model/SolarTerm'
import { Poetry } from '../model/Poetry'
import { TraditionalColor } from '../model/TraditionalColor'
import { PreferencesUtil } from '../common/utils/PreferencesUtil'
import router from '@ohos.router'
import { ConfigurationConstant } from '@kit.AbilityKit'

@Entry
@Component
struct SolarTermDetail {
  @State termId: string = ''
  @State solarTerm: SolarTerm | null = null
  @State allTerms: SolarTerm[] = []
  @State isFavorite: boolean = false
  @State relatedPoetry: Poetry[] = []
  @State relatedColors: TraditionalColor[] = []
  @State wheelAngle: number = 0
  @StorageProp('isDarkMode') isDark: boolean = false
  @StorageProp('fontSizeScale') fontSizeScale: number = 1.0
  private settings: RenderingContextSettings = new RenderingContextSettings(true)
  private context: RenderingContext = new RenderingContext(this.settings)

  aboutToAppear() {
    const params = router.getParams() as Record<string, string>
    if (params && params.id) {
      this.termId = params.id
      this.allTerms = dataRepo.getSolarTermList()
      this.loadTerm()
      this.checkFavorite()
      PreferencesUtil.addBrowseHistory(this.termId)
    }
  }

  private loadTerm() {
    const term = dataRepo.getSolarTermById(this.termId)
    if (term) {
      this.solarTerm = term
      this.relatedPoetry = dataRepo.getPoetryByIds(term.poetryIds)
      this.relatedColors = dataRepo.getColorsBySolarTerm(term.id)
      // 计算角度
      this.wheelAngle = term.index * (360 / 24)
    }
  }

  private async checkFavorite() {
    this.isFavorite = await PreferencesUtil.isFavorite(this.termId)
  }

  private async toggleFavorite() {
    this.isFavorite = await PreferencesUtil.toggleFavorite(this.termId)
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

        Text(this.solarTerm?.name || '')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)

        Text(this.isFavorite ? '❤️' : '🤍')
          .fontSize(22)
          .onClick(() => this.toggleFavorite())
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })

      // 内容
      Scroll() {
        Column() {
          // 环形选择器
          this.SolarTermWheel()

          // 节气名称和日期
          Column() {
            Text(this.solarTerm?.name || '')
              .fontSize(36 * this.fontSizeScale)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.accent'))

            Text(this.solarTerm?.date || '')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })

            Text(this.solarTerm?.description || '')
              .fontSize(15 * this.fontSizeScale)
              .fontColor($r('app.color.text_secondary'))
              .lineHeight(24)
              .margin({ top: 12 })
              .padding({ left: 16, right: 16 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
          .padding({ top: 8, bottom: 16 })

          // 三候
          if (this.solarTerm && this.solarTerm.threePeriods.length > 0) {
            Column() {
              Text('三候')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .margin({ bottom: 12 })

              ForEach(this.solarTerm.threePeriods, (period: string, index: number) => {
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

                  Text(period)
                    .fontSize(15)
                    .fontColor($r('app.color.text_primary'))
                    .layoutWeight(1)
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

          // 习俗
          if (this.solarTerm && this.solarTerm.customs.length > 0) {
            Column() {
              Text('习俗')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .margin({ bottom: 12 })

              ForEach(this.solarTerm.customs, (custom: string) => {
                Row() {
                  Text('·')
                    .fontSize(18)
                    .fontColor($r('app.color.accent'))
                    .margin({ right: 8 })

                  Text(custom)
                    .fontSize(15)
                    .fontColor($r('app.color.text_primary'))
                    .layoutWeight(1)
                    .lineHeight(24)
                }
                .width('100%')
                .margin({ top: 6 })
              }, (custom: string) => custom)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding(16)
            .borderRadius(12)
            .backgroundColor($r('app.color.surface'))
            .margin({ left: 16, right: 16, top: 12 })
          }

          // 饮食
          if (this.solarTerm && this.solarTerm.foods.length > 0) {
            Column() {
              Text('应季饮食')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .margin({ bottom: 12 })

              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(this.solarTerm.foods, (food: string) => {
                  Text(food)
                    .fontSize(14)
                    .fontColor($r('app.color.accent'))
                    .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                    .borderRadius(16)
                    .backgroundColor($r('app.color.tag_bg'))
                    .margin({ right: 8, bottom: 8 })
                }, (food: string) => food)
              }
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding(16)
            .borderRadius(12)
            .backgroundColor($r('app.color.surface'))
            .margin({ left: 16, right: 16, top: 12 })
          }

          // 关联传统色
          if (this.relatedColors.length > 0) {
            Column() {
              Text('节气色彩')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .margin({ bottom: 12 })

              Row() {
                ForEach(this.relatedColors, (color: TraditionalColor) => {
                  Column() {
                    Row()
                      .width(44)
                      .height(44)
                      .borderRadius(8)
                      .backgroundColor(color.hex)

                    Text(color.name)
                      .fontSize(11)
                      .fontColor($r('app.color.text_primary'))
                      .margin({ top: 4 })
                  }
                  .alignItems(HorizontalAlign.Center)
                  .margin({ right: 12 })
                }, (color: TraditionalColor) => color.id)
              }
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding(16)
            .borderRadius(12)
            .backgroundColor($r('app.color.surface'))
            .margin({ left: 16, right: 16, top: 12 })
          }

          // 关联诗词
          if (this.relatedPoetry.length > 0) {
            Column() {
              Text('相关诗词')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .margin({ bottom: 12 })

              ForEach(this.relatedPoetry, (poem: Poetry) => {
                Row() {
                  Column() {
                    Text(poem.title)
                      .fontSize(15)
                      .fontWeight(FontWeight.Medium)
                      .fontColor($r('app.color.text_primary'))

                    Text(`${poem.dynasty} · ${poem.author}`)
                      .fontSize(13)
                      .fontColor($r('app.color.text_secondary'))
                      .margin({ top: 4 })

                    Text(poem.content[0] || '')
                      .fontSize(13)
                      .fontColor($r('app.color.text_tertiary'))
                      .margin({ top: 2 })
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)

                  Text('>')
                    .fontSize(14)
                    .fontColor($r('app.color.text_tertiary'))
                }
                .width('100%')
                .padding(12)
                .borderRadius(8)
                .backgroundColor($r('app.color.background'))
                .margin({ top: 6 })
                .onClick(() => {
                  router.pushUrl({ url: 'pages/PoetryDetail', params: { id: poem.id } })
                })
              }, (poem: Poetry) => poem.id)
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

  // 环形选择器
  @Builder
  SolarTermWheel() {
    Stack() {
      // 外环 - 24个节气
      Canvas(this.context)
        .width(280)
        .height(280)
        .onReady(() => {
          this.drawWheel()
        })

      // 中心 - 当前节气
      Column() {
        Text(this.solarTerm?.name || '')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.accent'))
      }
      .width(80)
      .height(80)
      .borderRadius(40)
      .backgroundColor($r('app.color.surface'))
      .justifyContent(FlexAlign.Center)
      .shadow({ radius: 8, color: 'rgba(0,0,0,0.1)' })
    }
    .width(280)
    .height(280)
    .margin({ top: 16 })
    .rotate({ angle: -this.wheelAngle })
    .animation({ duration: 300, curve: Curve.EaseInOut })
    .gesture(
      RotationGesture()
        .onActionEnd((event: GestureEvent) => {
          // 根据旋转角度选择节气
          const step = 360 / 24
          const newIndex = Math.round((this.wheelAngle + event.angle) / step) % 24
          const normalizedIndex = ((newIndex % 24) + 24) % 24
          if (normalizedIndex < this.allTerms.length) {
            this.termId = this.allTerms[normalizedIndex].id
            this.loadTerm()
          }
        })
    )
  }

  private drawWheel() {
    const cx = 140
    const cy = 140
    const radius = 120
    const step = 360 / 24

    const ringColor = this.isDark ? '#3A3A3A' : '#E8E0D0'
    const dotActiveColor = this.isDark ? '#D4A84B' : '#C04851'
    const dotInactiveColor = this.isDark ? '#666666' : '#999999'
    const textActiveColor = this.isDark ? '#D4A84B' : '#C04851'
    const textInactiveColor = this.isDark ? '#AAAAAA' : '#666666'

    // 画外环
    this.context.beginPath()
    this.context.arc(cx, cy, radius, 0, Math.PI * 2)
    this.context.strokeStyle = ringColor
    this.context.lineWidth = 2
    this.context.stroke()

    // 画24个节气点
    this.allTerms.forEach((term, index) => {
      const angle = (index * step - 90) * Math.PI / 180
      const x = cx + (radius - 20) * Math.cos(angle)
      const y = cy + (radius - 20) * Math.sin(angle)

      this.context.beginPath()
      this.context.arc(x, y, term.id === this.termId ? 8 : 4, 0, Math.PI * 2)
      this.context.fillStyle = term.id === this.termId ? dotActiveColor : dotInactiveColor
      this.context.fill()

      // 节气名
      const textX = cx + (radius + 2) * Math.cos(angle)
      const textY = cy + (radius + 2) * Math.sin(angle)
      this.context.font = term.id === this.termId ? '12px bold' : '10px'
      this.context.fillStyle = term.id === this.termId ? textActiveColor : textInactiveColor
      this.context.textAlign = 'center'
      this.context.textBaseline = 'middle'
      this.context.fillText(term.name, textX, textY)
    })
  }
}
