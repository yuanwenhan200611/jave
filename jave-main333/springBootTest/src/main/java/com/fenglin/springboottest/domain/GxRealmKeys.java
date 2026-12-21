package com.fenglin.springboottest.domain;

import com.fenglin.springboottest.entity.GxRealm;

/**
 * 探索鬼域 -> 鬼域模板 key 的映射，用于把"已驾驭诡异"与"鬼域契约收服"状态对应起来。
 * 关键词顺序与 {@link GxDomainTemplates#keyForCommission} 保持一致，越具体越靠前。
 */
public final class GxRealmKeys {
    private GxRealmKeys() {}

    /** 按鬼域名称+地点+简介推断其对应的副本 domain key；鬼当铺返回空串。 */
    public static String keyForRealm(GxRealm r) {
        if (r == null || "pawn".equals(r.getZone())) return "";
        String s = (r.getName() == null ? "" : r.getName()) + " " +
                   (r.getLocation() == null ? "" : r.getLocation()) + " " +
                   (r.getIntro() == null ? "" : r.getIntro());
        // 10 个具名厉鬼专属副本（优先匹配，避免落入通用关键词）
        if (s.contains("敲门鬼")) return "knocker";
        if (s.contains("鬼眼")) return "guiyan";
        if (s.contains("无头鬼影")) return "wutou";
        if (s.contains("鬼差")) return "guichai";
        if (s.contains("鬼邮局")) return "youju";
        if (s.contains("鬼画")) return "guihua";
        if (s.contains("鬼湖")) return "guihu";
        if (s.contains("饿死鬼")) return "esi";
        if (s.contains("鬼公交")) return "guijiao";
        if (s.contains("半面尸")) return "banmian";
        if (s.contains("404") || s.contains("长明") || s.contains("不灭")) return "apartment";
        if (s.contains("地铁") || s.contains("13号线") || s.contains("空车")) return "subway";
        if (s.contains("电台") || s.contains("点歌") || s.contains("频率")) return "radio";
        if (s.contains("殡仪") || s.contains("冷藏") || s.contains("第七具")) return "morgue";
        if (s.contains("走廊") || s.contains("门牌") || s.contains("多出的门")) return "corridor";
        if (s.contains("写字楼") || s.contains("金融") || s.contains("打字")) return "office";
        if (s.contains("电梯") || s.contains("负一层")) return "lift";
        if (s.contains("站台") || s.contains("红衣") || s.contains("火车")) return "station";
        if (s.contains("教室") || s.contains("中学") || s.contains("回声")) return "school";
        if (s.contains("枯井") || s.contains("古井") || s.contains("荒村")) return "well";
        return "generic";
    }
}
