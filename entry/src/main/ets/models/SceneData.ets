// models/SceneData.ets
import util from '@ohos.util';

export interface SceneContent {
  name?: string;
  describe?: string[];
  road?: string[];
}

export interface SceneInfo {
  file: string;
  key: string;
}

export class SceneData {
  private static instance: SceneData;
  private sceneIndex: Record<string, SceneInfo> = {};
  private textIndex: Record<string, SceneInfo> = {};
  private fileCache: Record<string, Record<string, Object>> = {};
  private basePath: string = '';

  sceneRoad: string[] = ['蒙德城'];
  currentPointer: number = 0;
  isBFDisabled: boolean = false;
  isBtnDisabled: boolean = false;
  private context: Context;

  private constructor(context: Context) {
    this.context = context;
  }

  // 日志模块
  subActions: string[] = [];
  subRules: string[] = [];
  addActions(target: string, action: string, source: string = '你',): void {
    this.subActions.unshift(`${source}${action}${target}`);
    if (this.subActions.length > 50) this.subActions.pop();
  }
  getRules(rules: string[]): void{
    if (this.subRules.length === 0) {
      this.subRules = rules;
    }else{
      this.subRules.push(...rules)
    }
  }


  static getInstance(context?: Context): SceneData {
    if (!SceneData.instance && context) {
      SceneData.instance = new SceneData(context);
    }
    return SceneData.instance;
  }

  async loadIndexes(): Promise<void> {
    try {
      // 加载场景索引
      const sceneJson = await this.loadRawFile('textual_materials/scene_index.json');

      const sceneData = JSON.parse(sceneJson) as Record<string, Object>;
      this.basePath = sceneData.base_path as string || '';
      this.sceneIndex = {};
      Object.keys(sceneData).forEach(key => {
        if (key !== 'base_path') {
          this.sceneIndex[key] = sceneData[key] as SceneInfo;
        }
      });

      // 加载说明索引
      const textJson = await this.loadRawFile('textual_materials/explanation_index.json');
      const textData = JSON.parse(textJson) as Record<string, Object>;
      Object.keys(textData).forEach(key => {
        if (key !== 'base_path') {
          this.textIndex[key] = textData[key] as SceneInfo;
        }
      });
    } catch (error) {
      console.error('加载索引失败:', error);
    }
  }

  async loadMainText(sceneName: string): Promise<SceneContent | null> {
    try {
      let sceneInfo = this.sceneIndex[sceneName];
      if (!sceneInfo) {
        sceneInfo = this.sceneIndex['not_found'];
      }

      const filePath = this.basePath + sceneInfo.file;
      let content: Record<string, Object>;

      if (this.fileCache[filePath]) {
        content = this.fileCache[filePath];
      } else {
        const jsonStr = await this.loadRawFile(filePath);
        content = JSON.parse(jsonStr);
        this.fileCache[filePath] = content;
      }

      const sceneData = content[sceneInfo.key] as Record<string, Object>;
      this.sceneRoad.push(sceneData.name as string);
      this.currentPointer ++;
      return {
        name: sceneData.name as string,
        describe: sceneData.describe as string[],
        road: sceneData.road as string[]
      };
    } catch (error) {
      console.error('加载场景失败:', error);
      return null;
    }
  }

  async loadSubText(textName: string): Promise< string[] > {
    try {
      const textInfo = this.textIndex[textName];
      if (!textInfo) {
        return [];
      }

      const filePath = this.basePath + textInfo.file;
      let content: Record<string, Object>;

      if (this.fileCache[filePath]) {
        content = this.fileCache[filePath];
      } else {
        const jsonStr = await this.loadRawFile(filePath);
        content = JSON.parse(jsonStr);
        this.fileCache[filePath] = content;
      }

      const textData = content[textInfo.key];
      if (Array.isArray(textData)) {
        return textData as string[];
      }
      return [];
    } catch (error) {
      console.error('加载副文本失败:', error);
      return [];
    }
  }

  private async loadRawFile(path: string): Promise<string> {
    try {
      const rawFile = await this.context.resourceManager.getRawFileContent(path);

      const textDecoder = util.TextDecoder.create('utf-8');
      return textDecoder.decodeToString(rawFile, { stream: false });

    } catch (error) {
      // 打印详细的错误信息
      console.error(`读取文件失败: ${path}`);
      console.error(`错误码: ${error.code}`);
      console.error(`错误信息: ${error.message}`);
      console.error(`完整错误: ${JSON.stringify(error)}`);
      return '{}';
    }
  }

  pushScene(sceneName: string): void {
    if (this.currentPointer > 0 && this.sceneRoad[this.currentPointer - 1] === sceneName) {
      this.currentPointer--;
    } else if (this.currentPointer < this.sceneRoad.length - 1 &&
      this.sceneRoad[this.currentPointer + 1] === sceneName) {
      this.currentPointer++;
    } else {
      if (this.currentPointer < this.sceneRoad.length - 1) {
        this.sceneRoad = this.sceneRoad.slice(0, this.currentPointer + 1);
      }
      this.sceneRoad.push(sceneName);
      if (this.currentPointer >= 4) {
        this.sceneRoad.shift();
      } else {
        this.currentPointer++;
      }
    }
  }

  goBack(): string | null {
    if (this.currentPointer > 0 && !this.isBFDisabled) {
      this.currentPointer--;
      return this.sceneRoad[this.currentPointer];
    }
    return null;
  }

  goForward(): string | null {
    if (this.currentPointer < this.sceneRoad.length - 1 && !this.isBFDisabled) {
      this.currentPointer++;
      return this.sceneRoad[this.currentPointer];
    }
    return null;
  }
}