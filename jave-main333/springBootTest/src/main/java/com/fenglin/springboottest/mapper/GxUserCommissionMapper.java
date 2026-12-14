package com.fenglin.springboottest.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fenglin.springboottest.entity.GxUserCommission;
import org.apache.ibatis.annotations.Mapper;

/** 我的委托记录 表访问 */
@Mapper
public interface GxUserCommissionMapper extends BaseMapper<GxUserCommission> {
}
