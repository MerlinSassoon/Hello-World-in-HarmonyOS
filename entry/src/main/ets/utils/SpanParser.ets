import { ActionConfig } from '../models/RichTextConfig';

export interface ParseResult {
  type: 'text' | 'element';
  content: string;
  id: string;
  classNames: string[];
  isInteractable: boolean;  // 是否可互动（用于控制透明度/样式）
  // 不再预先存储样式，在渲染时通过函数获取
}

// 标签解析器
export class SpanParser {
  private static cache: Map<string, ParseResult[]> = new Map();

  /**
   * 解析文本，将 <span> 标签转换为结构化数据
   * @param text 原始文本，可能包含 <span> 标签
   * @returns 解析后的片段数组
   */

  static parse(text: string): ParseResult[] {
    console.log('[SpanParser] ========== 开始解析 ==========');
    console.log('[SpanParser] 输入文本:', text);
    console.log('[SpanParser] 文本长度:', text.length);
    console.log('[SpanParser] 是否包含<span>:', text.includes('<span'));
    // 检查缓存
    if (SpanParser.cache.has(text)) {
      return SpanParser.cache.get(text)!;
    }

    const parts: ParseResult[] = [];
    // 匹配 <span id='xxx' class='yyy'>内容</span>
    // 支持 id 和 class 属性，顺序不限
    const regex = /<span\s+([^>]+)>(.*?)<\/span>/g;

    let lastIndex = 0;
    let match: RegExpExecArray | null;
    let matchCount = 0;

    while ((match = regex.exec(text)) !== null) {
      matchCount ++;
      console.log(`[SpanParser] 找到第 ${matchCount} 个匹配`);
      console.log(`[SpanParser] 匹配全文:`, match[0]);
      console.log(`[SpanParser] 属性部分:`, match[1]);
      console.log(`[SpanParser] 内容部分:`, match[2]);
      console.log(`[SpanParser] 匹配位置: ${match.index}`);
      // 添加标签前的普通文本
      if (match.index > lastIndex) {
        const plainText = text.substring(lastIndex, match.index);
        console.log(`[SpanParser] 添加前置普通文本:`, plainText);
        if (plainText) {
          parts.push({
            type: 'text',
            content: plainText,
            id: '',
            classNames: [],
            isInteractable: false
          });
        }
      }

      // 解析属性
      const attrString = match[1];
      const content = match[2];
      console.log(`[SpanParser] 开始解析属性: "${attrString}"`);
      // 提取 id
      const idMatch = /id=['"]([^'"]*)['"]/.exec(attrString);
      const id = idMatch ? idMatch[1] : content;
      console.log(`[SpanParser] 提取 id: "${id}" (${idMatch ? '从属性提取' : '使用内容作为id'})`);
      // 提取 class
      const classMatch = /class=['"]([^'"]*)['"]/.exec(attrString);
      const rawClass = classMatch ? classMatch[1] : '';
      const classNames = rawClass ? rawClass.split(/\s+/).filter(c => c) : [];
      console.log(`[SpanParser] 提取 rawClass: "${rawClass}"`);
      // 判断是否可互动
      let isInteractable = false;
      for (const cls of classNames) {
        console.log(`[SpanParser] 检查 class "${cls}" 是否在 ActionConfig 中:`, ActionConfig[cls] !== undefined);
        if (ActionConfig[cls] !== undefined) {
          isInteractable = true;
        }
      }
      console.log(`[SpanParser] isInteractable: ${isInteractable}`);

      // 添加可交互元素
      const elementPart: ParseResult = {
        type: 'element',
        content: content,
        id: id,
        classNames: classNames,
        isInteractable: isInteractable
      };
      console.log(`[SpanParser] 添加元素:`, JSON.stringify(elementPart));
      parts.push(elementPart);

      lastIndex = match.index + match[0].length;
      console.log(`[SpanParser] 更新 lastIndex = ${lastIndex}`);
    }

    console.log(`[SpanParser] 共找到 ${matchCount} 个标签匹配`);


    // 添加剩余的普通文本
    if (lastIndex < text.length) {
      const remainingText = text.substring(lastIndex);
      console.log(`[SpanParser] 添加剩余文本: "${remainingText}"`);
      if (remainingText) {
        parts.push({
          type: 'text',
          content: remainingText,
          id: '',
          classNames: [],
          isInteractable: false
        });
      }
    }
    console.log(`[SpanParser] 解析完成，共 ${parts.length} 个片段`);
    console.log('[SpanParser] 最终结果:', JSON.stringify(parts, null, 2));
    console.log('[SpanParser] ========== 解析结束 ==========');
    // 存入缓存
    SpanParser.cache.set(text, parts);
    return parts;
  }

  /**
   * 检查文本是否包含 span 标签
   * @param text 待检查的文本
   * @returns 是否包含标签
   */
  static hasSpanTags(text: string): boolean {
    return text.includes('<span');
  }

  /**
   * 清除缓存（用于测试或内存管理）
   */
  static clearCache(): void {
    SpanParser.cache.clear();
  }
}