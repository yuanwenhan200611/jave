package com.fenglin.springboottest.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fenglin.springboottest.entity.GxFacility;
import org.apache.ibatis.annotations.Mapper;

/** 据点布置 表访问 */
@Mapper
public interface GxFacilityMapper extends BaseMapper<GxFacility> {
}
