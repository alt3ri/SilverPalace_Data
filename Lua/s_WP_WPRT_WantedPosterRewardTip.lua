local s_WP_WPRT_WantedPosterRewardTip = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPRT_WantedPosterRewardTip:OnConstruct(waitingList)
  self.bCanShowNext = true
  self.CurWaitingInfoList = {}
end

function s_WP_WPRT_WantedPosterRewardTip:OnInitialize(waitingList)
  self.CurRewardType = self.SubModuleConfig.RewardType.Bless
  self.CurInfoIDList = {}
  self.CurWaitingInfoList = {}
  self.LastMainPanelWidgetName = "UMG_WP_WPRT_UsefulPanel"
  self.bCanShowNext = true
  self.UsefulPanel_Lua = self.ViewModel:GetWidgetLuaObject("UMG_WP_WPRT_UsefulPanel")
  self.Bless_Lua = self.ViewModel:GetWidgetLuaObject("UMG_WP_WPRT_Bless")
  self.Relic_Lua = self.ViewModel:GetWidgetLuaObject("UMG_WP_WPRT_Relic")
  self.Gem_Lua = self.ViewModel:GetWidgetLuaObject("UMG_WP_WPRT_Gem")
end

function s_WP_WPRT_WantedPosterRewardTip:OnUnInitialize()
  self.CurWaitingInfoList = {}
end

function s_WP_WPRT_WantedPosterRewardTip:OnInitializeNetworkData(waitingList)
end

function s_WP_WPRT_WantedPosterRewardTip:OnActive()
end

function s_WP_WPRT_WantedPosterRewardTip:OnClear(waitingList)
end

function s_WP_WPRT_WantedPosterRewardTip:StartShowRewardList()
  if not self.bCanShowNext then
    return
  end
  self.bCanShowNext = false
  self:ShowRewardList()
end

function s_WP_WPRT_WantedPosterRewardTip:ShowRewardList()
  local CurInfo = self.CurWaitingInfoList[1]
  if not CurInfo then
    return
  end
  local CurActiveWidgetLua = self:GetCurActiveWidgetLua()
  if CurActiveWidgetLua then
    CurActiveWidgetLua:Close()
  end
  self.CurRewardType = CurInfo.RewardType
  if CurInfo.RewardType == self.SubModuleConfig.RewardType.Bless then
    self.Bless_Lua:Open(CurInfo.DataIDList)
  elseif CurInfo.RewardType == self.SubModuleConfig.RewardType.Relic then
    self.Relic_Lua:Open(CurInfo.DataIDList)
  elseif CurInfo.RewardType == self.SubModuleConfig.RewardType.RelicNegative then
    self.Relic_Lua:Open(CurInfo.DataIDList)
  elseif CurInfo.RewardType == self.SubModuleConfig.RewardType.Gem then
    self.Gem_Lua:Open(CurInfo.DataIDList)
  end
  _SP.Logger.Log(" s_WP_WPRT_WantedPosterRewardTip:ShowRewardList RewardType is ", CurInfo.RewardType)
  table.remove(self.CurWaitingInfoList, 1)
end

function s_WP_WPRT_WantedPosterRewardTip:EndShowRewardList()
  self.bCanShowNext = true
  if #self.CurWaitingInfoList > 0 then
    self:StartShowRewardList()
  else
    local CurActiveWidgetLua = self:GetCurActiveWidgetLua()
    if CurActiveWidgetLua then
      CurActiveWidgetLua:Close()
    end
    self.ParentSubModule:OnEventEnd()
  end
end

function s_WP_WPRT_WantedPosterRewardTip:OpenRewardTipUI(RewardType, DataIDList)
  if not RewardType or not DataIDList then
    self.ParentSubModule:OnEventEnd()
    return
  end
  local CopyDataIDList = _SP.DeepCopyTable(DataIDList, {})
  local Info = {RewardType = RewardType, DataIDList = CopyDataIDList}
  self.CurWaitingInfoList[#self.CurWaitingInfoList + 1] = Info
  self:StartShowRewardList()
end

function s_WP_WPRT_WantedPosterRewardTip:GetCurActiveWidgetLua()
  if self.CurRewardType == self.SubModuleConfig.RewardType.Bless then
    return self.Bless_Lua
  elseif self.CurRewardType == self.SubModuleConfig.RewardType.Relic then
    return self.Relic_Lua
  elseif self.CurRewardType == self.SubModuleConfig.RewardType.RelicNegative then
    return self.Relic_Lua
  elseif self.CurRewardType == self.SubModuleConfig.RewardType.Gem then
    return self.Gem_Lua
  end
end

return s_WP_WPRT_WantedPosterRewardTip
