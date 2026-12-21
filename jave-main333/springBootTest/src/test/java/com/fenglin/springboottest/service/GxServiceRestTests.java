package com.fenglin.springboottest.service;

import com.fenglin.springboottest.entity.GxStatus;
import com.fenglin.springboottest.mapper.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.time.LocalDateTime;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

class GxServiceRestTests {

    private GxService service;
    private GxStatusMapper statusMapper;
    private GxStatus status;

    @BeforeEach
    void setUp() {
        statusMapper = mock(GxStatusMapper.class);
        service = new GxService(mock(GxCodexMapper.class), mock(GxCommissionMapper.class),
                mock(GxUserCommissionMapper.class), mock(GxRelicMapper.class), mock(GxTamedMapper.class),
                mock(GxSupplyMapper.class), mock(GxInventoryMapper.class), mock(GxFacilityMapper.class), statusMapper,
                mock(GxRecordMapper.class), mock(GxSearchHistoryMapper.class), mock(GxRealmMapper.class),
                mock(GxPawnWishMapper.class), mock(GxPawnTradeMapper.class));
        status = new GxStatus();
        status.setUsername("tester");
        status.setErosion(30);
        when(statusMapper.selectById("tester")).thenReturn(status);
    }

    @Test
    void rejectsRestAtHighErosion() {
        status.setErosion(70);
        IllegalArgumentException error = assertThrows(IllegalArgumentException.class, () -> service.rest("tester"));
        assertTrue(error.getMessage().contains("休息无效"));
        assertNull(status.getLastRestTime());
        verify(statusMapper, never()).updateById(any(GxStatus.class));
    }

    @Test
    void rejectsRestDuringCooldown() {
        status.setLastRestTime(LocalDateTime.now());
        IllegalArgumentException error = assertThrows(IllegalArgumentException.class, () -> service.rest("tester"));
        assertTrue(error.getMessage().contains("冷却中"));
        assertEquals(30, status.getErosion());
        verify(statusMapper, never()).updateById(any(GxStatus.class));
    }

    @Test
    void restsAfterCooldownAndStartsNewCooldown() {
        status.setLastRestTime(LocalDateTime.now().minusMinutes(11));
        var result = service.rest("tester");
        assertEquals(24, result.get("erosion"));
        assertEquals(24, status.getErosion());
        assertNotNull(status.getLastRestTime());
        assertEquals(600L, result.get("cooldownSeconds"));
    }

    @Test
    void reportsHighErosionAsUnavailable() {
        status.setErosion(85);
        var state = (java.util.Map<?, ?>) service.base("tester").get("rest");
        assertEquals(false, state.get("available"));
        assertEquals("侵蚀过高，休息无效", state.get("reason"));
    }
}
