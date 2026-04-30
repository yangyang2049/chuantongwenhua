// 华夏手册 - 诗词详情页（朗读+注释+赏析）

import { dataRepo } from '../viewmodel/DataRepository'
import { Poetry, Annotation } from '../model/Poetry'
import { PreferencesUtil } from '../common/utils/PreferencesUtil'
import router from '@ohos.router'

@Entry
@Component
struct PoetryDetail {
  @State poetryId: string = ''
  @State poetry: Poetry | null = null
  @State isFavorite: boolean = false
  @State isReading: boolean = false
  @State currentReadLine: number = -1
  @State currentReadChar: number = -1
  @State showAnnotation: Annotation | null = null
  @State relatedPoetry: Poetry[] = []
  @StorageProp('fontSizeScale') fontSizeScale: number = 1.0
  private readTimer: number = -1

  aboutToAppear() {
    const params = router.getParams() as Record<string, string>
    if (params && params.id) {
      this.poetryId = params.id
      this.loadPoetry()
      this.checkFavorite()
      PreferencesUtil.addBrowseHistory(this.poetryId)
    }
  }

  aboutToDisappear() {
    this.stopReading()
  }

  private loadPoetry() {
    const p = dataRepo.getPoetryById(this.poetryId)
    if (p) {
      this.poetry = p
      // 加载关联诗词
      this.relatedPoetry = dataRepo.getPoetryByIds(p.relatedIds)
    }
  }

  private async checkFavorite() {
    this.isFavorite = await PreferencesUtil.isFavorite(this.poetryId)
  }

  private async toggleFavorite() {
    this.isFavorite = await PreferencesUtil.toggleFavorite(this.poetryId)
  }

  // 朗读模式 - 逐字高亮
  private startReading() {
    if (!this.poetry) return
    this.isReading = true
    this.currentReadLine = 0
    this.currentReadChar = 0

    this.readTimer = setInterval(() => {
      if (!this.poetry) {
        this.stopReading()
        return
      }
      const currentLine = this.poetry.content[this.currentReadLine]
      if (!currentLine) {
        this.stopReading()
        return
      }
      this.currentReadChar++
      if (this.currentReadChar >= currentLine.length) {
        this.currentReadLine++
        this.currentReadChar = 0
        if (this.currentReadLine >= this.poetry.content.length) {
          this.stopReading()
        }
      }
    }, 100) // 50ms每字
  }

  private stopReading() {
    this.isReading = false
    this.currentReadLine = -1
    this.currentReadChar = -1
    if (this.readTimer !== -1) {
      clearInterval(this.readTimer)
      this.readTimer = -1
    }
  }

  // 查找点击位置是否有注释
  private findAnnotation(lineIndex: number, charIndex: number): Annotation | null {
    if (!this.poetry) return null
    for (const ann of this.poetry.annotations) {
      if (ann.position[0] === lineIndex && charIndex >= ann.position[1] &&
        charIndex < ann.position[1] + ann.word.length) {
        return ann
      }
    }
    return null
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

        Text(this.poetry?.title || '')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        // 朗读按钮
        Text(this.isReading ? '⏸' : '🔊')
          .fontSize(22)
          .onClick(() => {
            if (this.isReading) {
              this.stopReading()
            } else {
              this.startReading()
            }
          })
          .margin({ right: 12 })

        // 收藏按钮
        Text(this.isFavorite ? '❤️' : '🤍')
          .fontSize(22)
          .onClick(() => this.toggleFavorite())
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 8 })

      // 内容
      Scroll() {
        Column() {
          // 诗词正文
          Column() {
            // 作者信息
            Row() {
              Text(this.poetry?.dynasty || '')
                .fontSize(14)
                .fontColor($r('app.color.accent'))

              Text(' · ')
                .fontSize(14)
                .fontColor($r('app.color.text_tertiary'))

              Text(this.poetry?.author || '')
                .fontSize(14)
                .fontColor($r('app.color.accent'))
            }
            .margin({ bottom: 20 })

            // 逐句展示，支持逐字高亮和注释
            if (this.poetry) {
              ForEach(this.poetry.content, (line: string, lineIndex: number) => {
                Row() {
                  ForEach(line.split(''), (char: string, charIndex: number) => {
                    Text(char)
                      .fontSize(22 * this.fontSizeScale)
                      .fontColor(
                        this.isReading && lineIndex === this.currentReadLine &&
                        charIndex <= this.currentReadChar
                          ? $r('app.color.accent')
                          : $r('app.color.text_primary')
                      )
                      .fontWeight(
                        this.isReading && lineIndex === this.currentReadLine &&
                        charIndex === this.currentReadChar
                          ? FontWeight.Bold
                          : FontWeight.Normal
                      )
                      .onClick(() => {
                        const ann = this.findAnnotation(lineIndex, charIndex)
                        if (ann) {
                          this.showAnnotation = ann
                        }
                      })
                  }, (char: string, charIndex: number) => `${lineIndex}-${charIndex}`)
                }
                .margin({ top: 8, bottom: 8 })
              }, (line: string, lineIndex: number) => `${lineIndex}`)
            }
          }
          .width('100%')
          .padding(24)
          .alignItems(HorizontalAlign.Center)
          .borderRadius(12)
          .backgroundColor($r('app.color.surface'))
          .margin({ left: 16, right: 16 })

          // 注释气泡
          if (this.showAnnotation) {
            Column() {
              Text(this.showAnnotation.word)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.accent'))
                .margin({ bottom: 4 })

              Text(this.showAnnotation.meaning)
                .fontSize(15)
                .fontColor($r('app.color.text_primary'))
                .lineHeight(24)
            }
            .width('100%')
            .padding(16)
            .borderRadius(12)
            .backgroundColor($r('app.color.surface'))
            .border({ width: 1, color: $r('app.color.accent') })
            .margin({ left: 16, right: 16, top: 12 })
            .alignItems(HorizontalAlign.Start)
          }

          // 译文
          if (this.poetry?.translation) {
            Column() {
              Text('译文')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .margin({ bottom: 8 })

              Text(this.poetry.translation)
                .fontSize(15)
                .fontColor($r('app.color.text_secondary'))
                .lineHeight(26)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding(16)
            .borderRadius(12)
            .backgroundColor($r('app.color.surface'))
            .margin({ left: 16, right: 16, top: 12 })
          }

          // 赏析
          if (this.poetry?.appreciation) {
            Column() {
              Text('赏析')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))
                .margin({ bottom: 8 })

              Text(this.poetry.appreciation)
                .fontSize(15)
                .fontColor($r('app.color.text_secondary'))
                .lineHeight(26)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding(16)
            .borderRadius(12)
            .backgroundColor($r('app.color.surface'))
            .margin({ left: 16, right: 16, top: 12 })
          }

          // 标签
          if (this.poetry && this.poetry.tags.length > 0) {
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.poetry.tags, (tag: string) => {
                Text(tag)
                  .fontSize(13)
                  .fontColor($r('app.color.accent'))
                  .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                  .borderRadius(12)
                  .backgroundColor($r('app.color.tag_bg'))
                  .margin({ right: 8, top: 4 })
              }, (tag: string) => tag)
            }
            .padding({ left: 16, right: 16, top: 12 })
          }

          // 关联推荐
          if (this.relatedPoetry.length > 0) {
            Column() {
              Text('相关推荐')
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
                  this.poetryId = poem.id
                  this.showAnnotation = null
                  this.stopReading()
                  this.loadPoetry()
                  this.checkFavorite()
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
        .padding({ top: 8 })
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
  }
}
