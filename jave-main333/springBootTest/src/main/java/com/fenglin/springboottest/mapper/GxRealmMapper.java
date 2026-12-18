package com.fenglin.springboottest.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fenglin.springboottest.entity.GxRealm;
import org.apache.ibatis.annotations.Mapper;

/** 探索鬼域目录 表访问 */
@Mapper
public interface GxRealmMapper extends BaseMapper<GxRealm> {
}
