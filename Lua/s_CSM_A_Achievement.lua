local s_CSM_A_Achievement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_A_Achievement:OnConstruct()
  self.DataStore = _SP.MakeClass("Module/CommonSubModule/SubModule_Achievement/Data/It_Achievement_DataStore").New()
  self.OnAchievementUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.AchievementQueryRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ACHIEVEMENT_QUERY.cmd, self, self.OnAchievementQueryRsp)
  self.AchievementCompleteNtfHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ACHIEVEMENT_COMPLETE_NOTIFY.cmd, self, self.OnAchievementNtf)
  self.AchievementClaimRewardRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ACHIEVEMENT_CLAIM_REWARD.cmd, self, self.OnAchievementClaimRewardRsp)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_CSM_A_Achievement:OnInitialize(WaitingList)
  if _SP.NetWork:IsNetMode() then
    self:InitNetData(WaitingList)
  end
end

function s_CSM_A_Achievement:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self.AchievementQueryRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.AchievementCompleteNtfHandle)
  _SP.NetWork:UnRegisterNetHandler(self.AchievementClaimRewardRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
  self.DataStore = nil
end

function s_CSM_A_Achievement:OnEstablish()
  _SP.Logger.Log("[Achievement] s_CSM_A_Achievement:OnEstablish")
  if self.WaitingAchievementDataHandle and not self.bAchievementDataValid then
    _SP.Logger.Log("[Achievement] s_CSM_A_Achievement:OnEstablish, re-send achievement query request")
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ACHIEVEMENT_QUERY, {}, false)
  end
end

function s_CSM_A_Achievement:InitNetData(WaitingList)
  _SP.Logger.Log("[Achievement] s_CSM_A_Achievement:InitNetData")
  if WaitingList then
    self.WaitingAchievementDataHandle = WaitingList:RegisterWaitingList(self.SubSystemName .. "AchievementData")
  else
    _SP.Logger.LogWarn("[Achievement] s_CSM_A_Achievement:InitNetData Invalid WaitingList")
  end
  self.bAchievementDataValid = false
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ACHIEVEMENT_QUERY, {}, false)
end

function s_CSM_A_Achievement:OnAchievementQueryRsp(MsgInfo)
  if self.WaitingAchievementDataHandle ~= nil then
    self.WaitingAchievementDataHandle:OnWaitingOver()
    self.WaitingAchievementDataHandle = nil
  end
  if 0 == MsgInfo.result then
    self.bAchievementDataValid = true
    if not next(self.DataStore.AchievementInfo) then
      self.DataStore:InitDataTable()
      self:BuildAchievementRedDotHierarchy()
    end
    self.DataStore:InitServerData(MsgInfo)
    self:InitRedDot()
  else
    _SP.Logger.LogFormat("[Achievement] s_CSM_A_Achievement:OnAchievementQueryRsp:Fail, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_A_Achievement:OnAchievementNtf(MsgInfo)
  _SP.Logger.LogFormat("[Achievement] s_CSM_A_Achievement:OnAchievementNtf achievement_id:%q", MsgInfo.achievement_id)
  local BottomPopupModule = self:GetOtherSubModule("BottomPopup")
  if BottomPopupModule then
    local Info = {
      TipType = BottomPopupModule.SubModuleConfig.BottomPopupType.Achievement,
      Data = {
        AchievementID = MsgInfo.achievement_id
      }
    }
    _SP.Logger.LogFormat("[Achievement] s_CSM_A_Achievement:OnAchievementNtf BottomPopupModule:PushNewTip achievement_id:%q", MsgInfo.achievement_id)
    BottomPopupModule:PushNewTip(Info)
  end
end

function s_CSM_A_Achievement:GetAchievementSum()
  return self.DataStore:GetAchievementSum()
end

function s_CSM_A_Achievement:GetCategoryInfo(CategoryID)
  return self.DataStore:GetAchievementCategoryInfo(CategoryID)
end

function s_CSM_A_Achievement:GetGroupInfo(GroupID)
  return self.DataStore:GetAchievementGroupInfo(GroupID)
end

function s_CSM_A_Achievement:GetAchievementInfo(AchievementID)
  return self.DataStore:GetAchievementInfo(AchievementID)
end

function s_CSM_A_Achievement:GetAllClaimableAchievement()
  return self.DataStore:GetAllClaimableAchievement()
end

function s_CSM_A_Achievement:ReqClaimAchievement(GroupList, AchievementList)
  if not GroupList and not AchievementList then
    _SP.Logger.LogWarn("[Achievement] s_CSM_A_Achievement:ReqClaimAchievement all nil params")
    return
  end
  _SP.Logger.Log("[Achievement] s_CSM_A_Achievement:ReqClaimAchievement")
  local ReqBody = {
    all_achievement_ids = AchievementList or {},
    all_achievement_group_ids = GroupList or {}
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ACHIEVEMENT_CLAIM_REWARD, ReqBody, true)
end

function s_CSM_A_Achievement:OnAchievementClaimRewardRsp(MsgInfo)
  if 0 == MsgInfo.result then
    self.DataStore:UpdateServerReward(MsgInfo)
    self.OnAchievementUpdateDelegate:Broadcast(MsgInfo.all_achievement_ids, MsgInfo.all_achievement_group_ids)
    self:UpdateRedDotOnClaimed(MsgInfo.all_achievement_group_ids, MsgInfo.all_achievement_ids)
  else
    _SP.Logger.LogFormat("[Achievement] s_CSM_A_Achievement:OnAchievementClaimRewardRsp:Fail, result = %q", _SP.NetWork:GetErrorMessage(MsgInfo.result))
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
  end
end

function s_CSM_A_Achievement:BuildAchievementRedDotHierarchy()
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    return
  end
  local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  for _, CategoryData in pairs(self.DataStore.AchievementCategoryInfo) do
    for _, GroupID in pairs(CategoryData.AchievementGroupList) do
      local GroupInfo = self:GetGroupInfo(GroupID)
      if GroupInfo then
        local DynamicInfos = {
          {
            RedDotConfigType = RedDotClientConfigType.Achievement_CategoryTab_1,
            DynamicId = CategoryData.ID
          },
          {
            RedDotConfigType = RedDotClientConfigType.Achievement_CategoryTab_2,
            DynamicId = GroupID
          }
        }
        RedDotUIModule:AddMultiLayerDynamicRedDotNode(DynamicInfos)
        local DynamicInfos_Reward = {
          {
            RedDotConfigType = RedDotClientConfigType.Achievement_CategoryTab_2,
            DynamicId = GroupID
          },
          {
            RedDotConfigType = RedDotClientConfigType.Achievement_CategoryTab_2_RewardItem,
            DynamicId = GroupID
          }
        }
        RedDotUIModule:AddMultiLayerDynamicRedDotNode(DynamicInfos_Reward)
        for _, AchievementID in pairs(GroupInfo.AchievementList) do
          local AchievementDynamicInfos = {
            {
              RedDotConfigType = RedDotClientConfigType.Achievement_CategoryTab_2,
              DynamicId = GroupID
            },
            {
              RedDotConfigType = RedDotClientConfigType.Achievement_CategoryTab_3_RewardItem,
              DynamicId = AchievementID
            }
          }
          RedDotUIModule:AddMultiLayerDynamicRedDotNode(AchievementDynamicInfos)
        end
      end
    end
  end
end

function s_CSM_A_Achievement:InitRedDot()
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    return
  end
  local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local GroupClaimable, AchievementClaimable = self:GetAllClaimableAchievement()
  for _, GroupID in pairs(GroupClaimable) do
    RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Achievement_CategoryTab_2_RewardItem, GroupID, true)
  end
  for _, AchievementID in pairs(AchievementClaimable) do
    RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Achievement_CategoryTab_3_RewardItem, AchievementID, true)
  end
end

function s_CSM_A_Achievement:UpdateRedDotOnClaimed(GroupList, AchievementList)
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not RedDotUIModule then
    return
  end
  local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  for _, GroupID in pairs(GroupList or {}) do
    RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Achievement_CategoryTab_2_RewardItem, GroupID, false)
  end
  for _, AchievementID in pairs(AchievementList or {}) do
    RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Achievement_CategoryTab_3_RewardItem, AchievementID, false)
  end
end

return s_CSM_A_Achievement
