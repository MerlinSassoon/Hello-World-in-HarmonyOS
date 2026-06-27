// ========== 样式配置 ==========

// 1. 粗细配置（魔物/非魔物）
export const WeightConfig: Record<string, FontWeight | number> = {
  '魔物': FontWeight.Bold,
  'default': FontWeight.Normal
};

// 3. 颜色配置（元素类型）
export const ColorConfig: Record<string, ResourceColor> = {
  '水元素': $r('app.color.Hydro'),
  '冰元素': $r('app.color.Cyro'),
  '草元素': $r('app.color.Dendro'),
  '火元素': $r('app.color.Pyro'),
  '雷元素': $r('app.color.Electro'),
  '风元素': $r('app.color.Anemo'),
  '岩元素': $r('app.color.Geo'),
  'default': $r('app.color.Physical')
};

// ========== 行为配置 ==========

export const ActionConfig: Record<string, string> = {
  '魔物': 'combat',
  '场景': 'navigate',
  '人物': 'dialogue',
  '物品': 'pickup',
  "建筑": 'comein'
};

// ========== 辅助函数 ==========

export function getFontWeight(classNames: string[]): FontWeight | number {
  if (classNames.includes('魔物')) return WeightConfig['魔物'];
  return WeightConfig['default'];
}

export function getFontColor(classNames: string[]): ResourceColor {
  const elementTypes = ['水元素', '冰元素', '草元素', '火元素', '雷元素', '风元素', '岩元素'];
  for (const type of elementTypes) {
    if (classNames.includes(type)) {
      return ColorConfig[type];
    }
  }
  return ColorConfig['default'];
}

export function getAction(classNames: string[]): string {
  for (const cls of classNames) {
    if (ActionConfig[cls]) return ActionConfig[cls];
  }
  return 'default';
}