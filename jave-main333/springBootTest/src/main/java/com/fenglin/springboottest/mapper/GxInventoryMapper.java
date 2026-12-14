package com.fenglin.springboottest.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fenglin.springboottest.entity.GxInventory;
import org.apache.ibatis.annotations.Mapper;

/** 我的仓库物资 表访问 */
@Mapper
public interface GxInventoryMapper extends BaseMapper<GxInventory> {
}
