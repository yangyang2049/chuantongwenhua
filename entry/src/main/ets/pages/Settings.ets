// 华夏手册 - 设置页

import { PreferencesUtil, PREF_KEYS } from '../common/utils/PreferencesUtil'
import router from '@ohos.router'
import { ConfigurationConstant } from '@kit.AbilityKit'

@Entry
@Component
struct Settings {
  @State isDark: boolean = false
  @State fontSizeScale: number = 1.0

  async aboutToAppear() {
    this.isDark = await PreferencesUtil.getBoolean(PREF_KEYS.DARK_MODE, false)
    this.fontSizeScale = await PreferencesUtil.getNumber(PREF_KEYS.FONT_SIZE, 1.0)
    AppStorage.setOrCreate('fontSizeScale', this.fontSizeScale)
  }

  private applyColorMode(isDark: boolean) {
    const context = getContext(this)
    const colorMode = isDark ? ConfigurationConstant.ColorMode.COLOR_MODE_DARK :
      ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT
    context.getApplicationContext().setColorMode(colorMode)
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

        Text('设置')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })

      // 设置项
      List() {
        // 暗黑模式
        ListItem() {
          Row() {
            Text('外观')
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)

            Toggle({ type: ToggleType.Switch, isOn: this.isDark })
              .onChange((isOn: boolean) => {
                this.isDark = isOn
                AppStorage.setOrCreate('isDarkMode', isOn)
                PreferencesUtil.putBoolean(PREF_KEYS.DARK_MODE, isOn)
                this.applyColorMode(isOn)
              })
          }
          .width('100%')
          .padding(16)
          .borderRadius(12)
          .backgroundColor($r('app.color.surface'))
        }

        // 字体大小
        ListItem() {
          Column() {
            Row() {
              Text('字体大小')
                .fontSize(16)
                .fontColor($r('app.color.text_primary'))
                .layoutWeight(1)

              Text(this.getFontSizeLabel())
                .fontSize(14)
                .fontColor($r('app.color.text_tertiary'))
            }
            .width('100%')

            Slider({
              value: this.fontSizeScale,
              min: 0.8,
              max: 1.4,
              step: 0.1
            })
              .width('100%')
              .blockColor($r('app.color.accent'))
              .trackColor($r('app.color.divider'))
              .onChange((value: number) => {
                this.fontSizeScale = value
                AppStorage.setOrCreate('fontSizeScale', value)
                PreferencesUtil.putNumber(PREF_KEYS.FONT_SIZE, value)
              })
          }
          .width('100%')
          .padding(16)
          .borderRadius(12)
          .backgroundColor($r('app.color.surface'))
        }

        // 清除收藏
        ListItem() {
          Row() {
            Text('清除收藏数据')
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
            PreferencesUtil.putString(PREF_KEYS.FAVORITES, '[]')
            PreferencesUtil.putString(PREF_KEYS.BROWSE_HISTORY, '[]')
          })
        }

        // 关于
        ListItem() {
          Column() {
            Text('华夏手册')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))

            Text('V1.0.0')
              .fontSize(14)
              .fontColor($r('app.color.text_tertiary'))
              .margin({ top: 4 })

            Text('一本装在口袋里的华夏文化百科')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })

            Text('以沉浸式交互让用户随手翻、轻松学、深度记')
              .fontSize(13)
              .fontColor($r('app.color.text_tertiary'))
              .margin({ top: 2 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
          .padding(24)
          .borderRadius(12)
          .backgroundColor($r('app.color.surface'))
          .margin({ top: 16 })
        }
      }
      .width('100%')
      .layoutWeight(1)
      .padding({ left: 16, right: 16, top: 8 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }

  private getFontSizeLabel(): string {
    if (this.fontSizeScale <= 0.8) return '小'
    if (this.fontSizeScale <= 1.0) return '标准'
    if (this.fontSizeScale <= 1.2) return '大'
    return '特大'
  }
}