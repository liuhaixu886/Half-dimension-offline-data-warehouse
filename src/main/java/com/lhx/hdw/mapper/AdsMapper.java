package com.lhx.hdw.mapper;

import com.lhx.hdw.entity.*;
import org.apache.ibatis.annotations.Param;
import java.util.List;
import java.util.Map;

public interface AdsMapper {

    List<TradeStats> selectTradeStats(@Param("startDate") String startDate, @Param("endDate") String endDate);

    List<TradeStatsByProvince> selectTradeStatsByProvince(@Param("startDate") String startDate, @Param("endDate") String endDate);

    List<TradeStatsByTm> selectTradeStatsByTm(@Param("startDate") String startDate, @Param("endDate") String endDate);

    List<TradeStatsByCate> selectTradeStatsByCate(@Param("startDate") String startDate, @Param("endDate") String endDate);

    List<SkuCartFavorTop> selectSkuCartFavorTop(@Param("startDate") String startDate, @Param("endDate") String endDate);

    List<UserStats> selectUserStats(@Param("startDate") String startDate, @Param("endDate") String endDate);

    List<UserActionConvert> selectUserActionConvert(@Param("startDate") String startDate, @Param("endDate") String endDate);

    List<TrafficStatsByChannel> selectTrafficStatsByChannel(@Param("startDate") String startDate, @Param("endDate") String endDate);

    List<ProfileDistribution> selectProfileDistribution(@Param("dt") String dt);

    UserProfileDetail selectUserProfileDetail(@Param("userId") Long userId, @Param("dt") String dt);

    List<UserProfileDetail> selectUserProfileList(@Param("dt") String dt);

    List<UserRecommend> selectUserRecommend(@Param("userId") Long userId, @Param("dt") String dt);

    // 用户账号登录
    UserAccount selectUserByLoginName(@Param("loginName") String loginName);

    UserAccount selectUserById(@Param("userId") Long userId);

    // 用户购买历史
    List<Map<String, Object>> selectUserOrderHistory(@Param("userId") Long userId);
}
