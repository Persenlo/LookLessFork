import preferences from '@ohos.data.preferences'

/**
 * X心提供封装
 */
class NeoPreferencesUtil {
  // 创建一个Map类型用来存储pref的name,和pref
  prefMap: Map<string, preferences.Preferences> = new Map()

  // 加载Preferences
  async localPreferences(context: Context, name: string) {
    // 获取pref，返回的是一个Promise
    let pref = await preferences.getPreferences(context, name)
    // 将Pref填入PrefMap中
    this.prefMap.set(name, pref)
  }

  // 放Preferences数据
  async putPreferencesValue(name: string, key: string, value: preferences.ValueType) {
    // 从Map中获取pref
    let pref = this.prefMap.get(name)
    // 在pref中添加
    await pref?.put(key, value)
    // 将pref输入磁盘中
    await pref?.flush()
  }

  // 读Preferences数据
  async getPreferencesValue(name: string, key: string, defaultValue: preferences.ValueType) {

    // 从map中获取pref
    let pref = this.prefMap.get(name)
    return await pref?.get(key, defaultValue)
  }

  // 检查Preferences中是否存在特定的键
  async hasPreferencesValue(name: string, key: string, defaultValue: preferences.ValueType): Promise<boolean> {
    // 从map中获取pref
    let pref = this.prefMap.get(name);
    if (pref) {
      // 尝试获取键的值，如果返回的是默认值，则键不存在
      const value = await pref.get(key, defaultValue);
      return value !== defaultValue;
    }
    return false;
  }
}

const neoPreferencesUtil = new NeoPreferencesUtil()

export default neoPreferencesUtil