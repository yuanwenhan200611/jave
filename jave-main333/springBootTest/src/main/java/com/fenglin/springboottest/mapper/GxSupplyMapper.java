package com.fenglin.springboottest.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fenglin.springboottest.entity.GxSupply;
import org.apache.ibatis.annotations.Mapper;

/** 物资目录 表访问 */
@Mapper
public interface GxSupplyMapper extends BaseMapper<GxSupply> {
}
