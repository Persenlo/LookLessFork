import Intl from '@ohos.intl';

export class XFormat {
  static formatWithIntl(timestamp: number): string {
    const date = new Date(timestamp);
    const formatter = new Intl.DateTimeFormat('zh-CN', {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      second: '2-digit',
      hourCycle: 'h23' // 24小时制
    });
    return formatter.format(date);
  }

  static formatJson(jsonStr: string): string {
    try {
      const parsedObj: string = JSON.parse(jsonStr); // 解析JSON字符串
      return JSON.stringify(parsedObj, null, 2); // 缩进2个空格
    } catch (e) {
      console.error("JSON解析错误：" + e.message);
      return jsonStr; // 返回原始字符串
    }
  }

  static roundToTwoDecimals(value: number): number {
    return Math.round(value * 100) / 100;
  }

  static formatMtime(mtime: number): string {
    const date = new Date(mtime * 1000); // 转换为毫秒
    const now = new Date();
    // 判断是否为今天（基于本地时区）
    const isToday =
      date.getFullYear() === now.getFullYear() &&
        date.getMonth() === now.getMonth() &&
        date.getDate() === now.getDate();
    if (isToday) {
      // 显示时分（补零）
      const hours = date.getHours().toString().padStart(2, '0');
      const minutes = date.getMinutes().toString().padStart(2, '0');
      return `${hours}:${minutes}`;
    } else {
      // 显示年月日（格式：YYYY-MM-DD）
      const year = date.getFullYear();
      const month = (date.getMonth() + 1).toString().padStart(2, '0');
      const day = date.getDate().toString().padStart(2, '0');
      return `${year}-${month}-${day}`;
    }
  }

  static formatFileSize(size: number): string {
    if (size === 0) return '0 KB'; // 处理0字节的情况
    const units = ['KB', 'MB', 'GB'];
    const thresholds = [1024, 1024 * 1024, 1024 * 1024 * 1024];
    let unitIndex = 0;
    // 找到最大的合适单位
    while (size >= thresholds[unitIndex] && unitIndex < thresholds.length - 1) {
      unitIndex++;
    }
    // 计算转换后的值（始终以1024为基数）
    const value = size / Math.pow(1024, unitIndex);
    // 格式化数值：保留两位小数，并去除末尾的零和小数点
    const formattedValue = value.toFixed(2).replace(/\.?0+$/, '');
    return `${formattedValue} ${units[unitIndex]}`;
  }
}