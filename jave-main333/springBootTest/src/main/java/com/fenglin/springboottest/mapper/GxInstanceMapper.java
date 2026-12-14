package com.fenglin.springboottest.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fenglin.springboottest.entity.GxInstance;
import org.apache.ibatis.annotations.Mapper;

/** 副本实例 表访问 */
@Mapper
public interface GxInstanceMapper extends BaseMapper<GxInstance> {
}
