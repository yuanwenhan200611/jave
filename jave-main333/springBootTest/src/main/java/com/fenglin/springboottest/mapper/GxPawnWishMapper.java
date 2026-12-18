package com.fenglin.springboottest.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fenglin.springboottest.entity.GxPawnWish;
import org.apache.ibatis.annotations.Mapper;

/** 鬼当铺所求清单 表访问 */
@Mapper
public interface GxPawnWishMapper extends BaseMapper<GxPawnWish> {
}
