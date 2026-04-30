// 华夏手册 - 每日一卡组件

import { CardAnimConfig } from '../common/utils/CardAnimUtil'

@Component
export struct DailyCard {
  @Prop title: string = ''
  @Prop subtitle: string = ''
  @Prop content: string = ''
  @Prop type: string = 'poetry'
  @Prop bgColor1: string = '#2E5C8A'
  @Prop bgColor2: string = '#1A3A5C'
  @Prop onCardClick: () => void = () => {}
  @State cardScale: number = CardAnimConfig.SCALE_NORMAL
  @State rippleScale: number = 0
  @State rippleOpacity: number = 0

  build() {
    Stack() {
      // 水墨涟漪层
      Circle()
        .width(200)
        .height(200)
        .fill('rgba(255,255,255,0.15)')
        .scale({ x: this.rippleScale, y: this.rippleScale })
        .opacity(this.rippleOpacity)

      Column() {
        // 类型标签
        Text(this.getTypeLabel())
          .fontSize(12)
          .fontColor(Color.White)
          .opacity(0.8)
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .borderRadius(10)
          .backgroundColor('rgba(255,255,255,0.2)')

        Blank().height(16)

        // 标题
        Text(this.title)
          .fontSize(26)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        // 副标题
        if (this.subtitle) {
          Text(this.subtitle)
            .fontSize(14)
            .fontColor(Color.White)
            .opacity(0.8)
            .margin({ top: 6 })
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }

        Blank().height(16)

        // 内容
        Text(this.content)
          .fontSize(16)
          .fontColor(Color.White)
          .opacity(0.9)
          .maxLines(4)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .lineHeight(24)
      }
      .width('100%')
      .padding(24)
    }
    .width('100%')
    .borderRadius(12)
    .linearGradient({
      direction: GradientDirection.BottomRight,
      colors: [[this.bgColor1, 0], [this.bgColor2, 1]]
    })
    .scale({ x: this.cardScale, y: this.cardScale })
    .onClick(() => {
      // 涟漪动画
      this.rippleScale = 0
      this.rippleOpacity = 0.6
      animateTo({ duration: CardAnimConfig.SCALE_DURATION, curve: Curve.EaseOut }, () => {
        this.rippleScale = 3
        this.rippleOpacity = 0
      })
      this.onCardClick()
    })
    .gesture(
      LongPressGesture({ fingers: 1, repeat: false, duration: 200 })
        .onAction(() => {
          animateTo({ duration: 120, curve: Curve.Sharp }, () => {
            this.cardScale = CardAnimConfig.SCALE_PRESSED
          })
        })
        .onActionEnd(() => {
          animateTo({ duration: 200, curve: Curve.Friction }, () => {
            this.cardScale = CardAnimConfig.SCALE_NORMAL
          })
        })
    )
    .shadow({ radius: 8, color: 'rgba(0,0,0,0.15)', offsetY: 4 })
  }

  private getTypeLabel(): string {
    const labels: Record<string, string> = {
      'poetry': '诗词',
      'solar_term': '节气',
      'custom': '习俗',
      'etiquette': '礼仪',
      'heritage': '非遗',
      'color': '传统色'
    }
    return labels[this.type] || '推荐'
  }
}
