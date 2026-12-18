package com.fenglin.springboottest.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fenglin.springboottest.entity.GxTamed;
import org.apache.ibatis.annotations.Mapper;

/** 已驾驭诡异 表访问 */
@Mapper
public interface GxTamedMapper extends BaseMapper<GxTamed> {
}
