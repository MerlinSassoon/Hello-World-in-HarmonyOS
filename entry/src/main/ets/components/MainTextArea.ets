// components/MainTextArea.ets
import { SceneContent } from '../models/SceneData';
import { SpanParser, ParseResult } from '../utils/SpanParser';
import { getFontWeight, getFontColor, getAction } from '../models/RichTextConfig';

@Extend(Span)
function spanStyle(part: ParseResult){
  .fontColor(part.isInteractable
    ? getFontColor(part.classNames)
    : Color.Gray)
  .fontWeight(part.isInteractable
    ? getFontWeight(part.classNames)
    : FontWeight.Normal)
}

@Component
export struct MainTextArea {
  @Prop sceneContent: SceneContent | null;
  @Prop currentScene: string;
  onNavigate: (target: string) => void = () => {};
  onElementClick: (
    id: string,           // 元素ID
    actionType: string,   // 行为类型：combat, navigate, dialogue, pick
    classNames: string[]  // 类名数组
  ) => void = () => {};

  // ========== 渲染函数放在这里 ==========
  // 渲染普通文本
  @Builder
  renderPlainText(paragraph: string) {
    Text(paragraph)
      .fontSize($r('app.float.text_normal_size'))
      .margin({ bottom: $r('app.float.margin_normal') })
      .textIndent($r('app.float.text_indent'))
      .width('100%')
  }

  // 渲染单个片段（文本或可点击元素）
  @Builder
  renderPart(part: ParseResult) {
    if (part.type === 'text') {
      Span(part.content)
        .fontSize($r('app.float.text_normal_size'))
        .fontColor($r('app.color.main_text_color'))
    } else {
      Span(part.content)
        .fontSize($r('app.float.text_normal_size'))
        .spanStyle(part)
        .onClick(() => {
          if (part.isInteractable){
            this.onElementClick(part.id, getAction(part.classNames), part.classNames)
          }
        })
    }
  }

  // 渲染带标签的段落
  @Builder
  renderRichText(paragraph: string) {
    Text() {
      ForEach(
        SpanParser.parse(paragraph),
        (part: ParseResult) => {
        this.renderPart(part)
        },
        (part: ParseResult, index: number) => `${index}_${part.type}_${part.content}`)
    }
    .textIndent($r('app.float.text_indent'))
    .margin({ bottom: $r('app.float.margin_normal') })
  }

  // 段落渲染入口
  @Builder
  RenderParagraph(paragraph: string) {
    if (!paragraph || paragraph.length === 0) {
      // 空段落：不渲染任何内容
    } else if (!paragraph.includes('</span>')) {
      this.renderPlainText(paragraph)
    } else {
      this.renderRichText(paragraph)
    }
  }

  build() {
    Column() {
      // 标题
      Text(this.currentScene)
        .fontSize($r('app.float.text_title_size'))
        .fontWeight(FontWeight.Bold)
        .width('100%')        // 占满容器宽度
        .textAlign(TextAlign.Start)  // 文字左对齐
        .margin({ bottom: $r('app.float.margin_large') })

      // 内容区域（可滚动） 调整Scroll容器的大小，文字居上居左，自动首行缩进，解析函数奇怪操作，日志和前进后退匹配
      Scroll() {
        Column() {
          ForEach(this.sceneContent?.describe ?? [], (paragraph: string) => {
            this.RenderParagraph(paragraph)
          })
        }
      }
      .width('100%')
      .scrollBar(BarState.Off)
      .align(Alignment.TopStart)  // ✅ 让内容从顶部开始
      .layoutWeight(1)

      // 跳转按钮
      if (this.sceneContent?.road) {
        // ✅ 使用 Scroll 包裹 Row，实现横向滚动
        Scroll() {
          Row() {
            ForEach(this.sceneContent.road.slice(1), (target: string) => {
              Button(target)
                .margin($r('app.float.margin_small'))
                .backgroundColor($r('app.color.button_background'))
                .fontColor($r('app.color.button_text_color'))
                .onClick(() => this.onNavigate(target))
            })
          }
          .height('100%')  // Row 高度跟随 Scroll
          .padding({ left: 10, right: 10 })  // 左右留边距
        }
        .scrollable(ScrollDirection.Horizontal)  // ✅ 关键：设置为水平滚动
        .scrollBar(BarState.Off)               // 滚动条自动显示
        .height(50)  // 设置固定高度，或使用 layoutWeight
        .margin({ top: 15 })
        .width('100%')
      }
    }
    .width('100%')
    .height('100%')
    .padding(15)
    .backgroundColor(Color.White)
    .shadow({
      radius: 20,           // 阴影模糊半径（边缘扩散范围）
      color: $r('app.color.floating_shadow_color'),   // 发光颜色（4D表示30%透明度，实现柔和发光）
      offsetX: 0.2,           // 水平偏移（0表示居中）
      offsetY: 0.2            // 垂直偏移（0表示上下均匀）
    })
  }
}