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
        // —— 2026-12-22 原著/同人事件（与 GxDomainTemplates.keyForCommission 顺序一致）——
        if (s.contains("鬼绳")) return "guisheng";
        if (s.contains("鬼手") || s.contains("鬼掐人")) return "guishou";
        if (s.contains("人偶娃娃") || s.contains("301")) return "renou";
        if (s.contains("鬼镜")) return "guijing";
        if (s.contains("报纸鬼") || s.contains("旧报纸")) return "baozhi";
        if (s.contains("人头气球") || s.contains("红气球") || s.contains("红色气球")) return "qiqiu";
        if (s.contains("哭坟鬼") || s.contains("哭坟")) return "kufen";
        if (s.contains("鬼衣") || s.contains("寿衣")) return "shouyi";
        if (s.contains("敲门录音")) return "knockrec";
        if (s.contains("鬼婴")) return "guiying";
        if (s.contains("鬼橱")) return "guichu";
        if (s.contains("八音盒") || s.contains("钢琴") || s.contains("音乐厅")) return "musicbox";
        if (s.contains("凯撒") || s.contains("柴刀")) return "kaisa";
        if (s.contains("干尸新娘") || s.contains("鬼新娘") || s.contains("荒岭鬼宅")) return "xinniang";
        if (s.contains("幽灵船") || s.contains("航海图")) return "youling";
        if (s.contains("鬼喊人")) return "hanren";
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
