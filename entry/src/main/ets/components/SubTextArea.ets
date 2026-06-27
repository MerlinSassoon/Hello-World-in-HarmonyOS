// components/SubTextArea.ets

@Component
export struct SubTextArea {
  @Prop isCombatMode: boolean = false;
  @State autoScroll: boolean = false;
  private scroller: Scroller = new Scroller();
  @Link showSideBar: boolean;

  @Prop subActions: string[] = [];
  @Prop subRules: string[] = [];

  build() {
    Column() {
      // 标签页切换
      Row() {
        if (this.isCombatMode){
          Text('规则')
            .fontSize($r('app.float.text_title_size'))
            .fontWeight(FontWeight.Bold)
            .backgroundColor('#00000010')
            .margin(5)
            .width('80%')
        }else{
          Text('行动')
            .fontSize($r('app.float.text_title_size'))
            .fontWeight(FontWeight.Bold)
            .backgroundColor('#00000010')
            .margin(5)
            .width('80%')
        }

        // 关闭按钮
        Button({ type: ButtonType.Circle }) {
          Image($r('sys.media.ohos_ic_public_close'))
            .width(16)
            .height(16)
        }
        .width(28)
        .height(28)
        .backgroundColor('#00000010')
        .onClick(() => {
          this.getUIContext().animateTo({ duration: 200 }, () => {
            this.showSideBar = false  // 点击遮罩关闭
          });
        })

      }
      .width('100%')
      .height($r('app.float.navigation_bar_height'))
      .backgroundColor(Color.Orange)
      .justifyContent(FlexAlign.SpaceAround)
      .border({ width: { bottom: 1 }, color: '#E0E0E0' })
      .margin({ bottom: 10 })

      Blank()

      if (this.isCombatMode) {
        // 规则区域
        Scroll(this.scroller) {
          Column() {
            if (this.subRules.length > 0) {
              ForEach(this.subRules, (rule: string, index: number) => {
                if (rule.startsWith('<h2')) {
                  // 标题样式
                  Text(this.parseHtmlText(rule))
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .margin({ top: 10, bottom: 10 })
                    .width('100%')
                } else if (rule.startsWith('<hr/>')) {
                  // 分割线
                  Divider()
                    .margin({ top: 10, bottom: 10 })
                } else {
                  // 普通文本
                  Text(this.parseHtmlText(rule))
                    .fontSize(14)
                    .fontColor('#333333')
                    .margin({ bottom: 8 })
                    .lineHeight(22)
                    .width('100%')
                }
              })
            } else {
              Text('暂无规则说明')
                .fontSize(14)
                .fontColor('#999999')
                .margin({ top: 20 })
            }
          }
          .padding({ left: 10, right: 10, bottom: 15 })
          .width('100%')
        }
        .scrollBar(BarState.Auto)
        .align(Alignment.TopStart)
        .layoutWeight(1)
      } else {
        // 行动记录区域
        Column() {
          // 行动内容（可滚动）
          Scroll(this.scroller) {
            Column() {
              if (this.subActions.length === 0) {
                Text('暂无行动记录')
                  .fontSize(14)
                  .fontColor('#999999')
                  .margin({ top: 20 })
                  .width('100%')
                  .textAlign(TextAlign.Center)
              } else {
                ForEach(this.subActions, (log: string, index: number) => {
                  this.ActionLogItem(log, index)
                }, (log: string, index: number) => `${index}-${log}`)
              }
            }
            .padding({ left: 10, right: 10, bottom: 15 })
            .width('100%')
          }
          .scrollBar(BarState.Auto)
          .align(Alignment.TopStart)
          .layoutWeight(1)
          .onAreaChange(() => {
            if (this.autoScroll) {
              this.scroller.scrollEdge(Edge.Bottom);
            }
          })
        }
        .width('100%')
        .height('100%')
        .layoutWeight(1)
      }
    }
    .width(300)  // 侧边栏固定宽度
    .height('100%')  // 高度撑满
    .backgroundColor('#FAFAFA')
    //.position({ x: 0, y: 0 })  // 固定在左侧
    .shadow({ radius: 20, color: '#00000030', offsetX: 4 })  // 右侧阴影体现层次
    .transition(
      // 侧边栏滑入滑出动画
      TransitionEffect.asymmetric(
        // 进入动画：从左侧平移进来
        TransitionEffect.translate({ x: -300 })
          .animation({ duration: 300, curve: Curve.EaseOut }),
        // 退出动画：平移回左侧
        TransitionEffect.translate({ x: -300 })
          .animation({ duration: 200, curve: Curve.EaseIn })
      )
    )
  }

  @Builder
  ActionLogItem(log: string, index: number) {
    Row() {
      Text(log)
        .fontSize(14)
        .lineHeight(24)
        .width('100%')
        .textOverflow({ overflow: TextOverflow.None })
    }
    .padding({ top: 5, bottom: 5 })
    .border({
      width: { bottom: index === this.subActions.length - 1 ? 0 : 1 },
      color: '#F0F0F0'
    })
  }

  private parseHtmlText(html: string): string {
    // 简单解析HTML标签，提取纯文本
    let text = html;
    // 移除<h2>标签
    text = text.replace(/<\/?h2>/g, '');
    // 移除<span>标签但保留内容
    text = text.replace(/<span[^>]*>/g, '');
    text = text.replace(/<\/span>/g, '');
    // 移除<div>标签
    text = text.replace(/<\/?div[^>]*>/g, '');
    // 移除<hr/>
    text = text.replace(/<hr\s*\/?>/g, '');
    return text;
  }
}