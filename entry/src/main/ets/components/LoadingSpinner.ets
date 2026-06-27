// components/LoadingSpinner.ets
@Component
export struct LoadingSpinner {
  @State dotIndex: number = 0;
  private intervalId: number = -1;

  aboutToAppear(): void {
    this.intervalId = setInterval(() => {
      this.dotIndex = (this.dotIndex + 1) % 3;
    }, 500);
  }

  aboutToDisappear(): void {
    if (this.intervalId !== -1) {
      clearInterval(this.intervalId);
    }
  }

  build() {
    Column() {
      Row() {
        Text('加载中')
          .fontSize(16)
          .fontColor(Color.White)
        Text(['.', '..', '...'][this.dotIndex])
          .fontSize(16)
          .fontColor(Color.White)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.6)')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}