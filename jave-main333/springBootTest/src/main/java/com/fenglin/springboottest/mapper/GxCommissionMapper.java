package com.fenglin.springboottest.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fenglin.springboottest.entity.GxCommission;
import org.apache.ibatis.annotations.Mapper;

/** 委托任务 表访问 */
@Mapper
public interface GxCommissionMapper extends BaseMapper<GxCommission> {
}
