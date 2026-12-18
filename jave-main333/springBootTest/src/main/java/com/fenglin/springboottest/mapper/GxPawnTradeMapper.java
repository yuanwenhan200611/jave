package com.fenglin.springboottest.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fenglin.springboottest.entity.GxPawnTrade;
import org.apache.ibatis.annotations.Mapper;

/** 鬼当铺交易记录 表访问 */
@Mapper
public interface GxPawnTradeMapper extends BaseMapper<GxPawnTrade> {
}
