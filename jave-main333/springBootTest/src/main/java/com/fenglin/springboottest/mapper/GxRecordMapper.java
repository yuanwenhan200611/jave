package com.fenglin.springboottest.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.fenglin.springboottest.entity.GxRecord;
import org.apache.ibatis.annotations.Mapper;

/** 个人记录 表访问 */
@Mapper
public interface GxRecordMapper extends BaseMapper<GxRecord> {
}
