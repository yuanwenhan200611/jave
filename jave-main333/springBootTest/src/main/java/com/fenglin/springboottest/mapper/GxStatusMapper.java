package com.fenglin.springboottest.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fenglin.springboottest.entity.GxStatus;
import org.apache.ibatis.annotations.Mapper;

/** 个人状态 表访问 */
@Mapper
public interface GxStatusMapper extends BaseMapper<GxStatus> {
}
