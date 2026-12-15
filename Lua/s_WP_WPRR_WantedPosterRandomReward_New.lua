local s_WP_WPRR_WantedPosterRandomReward_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPRR_WantedPosterRandomReward_New:OnConstruct(waitingList)
  self.CurUID = nil
  self.CurRewardID = nil
  self.CurRewardType = _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Bless
  self.bWaitForCallBack = false
  self.bIsFinished = false
  self.DeActiveParams = nil
end

function s_WP_WPRR_WantedPosterRandomReward_New:OnInitialize(waitingList)
  self:InitializeIconLoader()
  self.Bless_Lua = self.ViewModel:GetWidgetLuaObject("UMG_WP_WPRR_Bless")
  self.Relic_Lua = self.ViewModel:GetWidgetLuaObject("UMG_WP_WPRR_Relic")
  self.Gem_Lua = self.ViewModel:GetWidgetLuaObject("UMG_WP_WPRR_Gem")
  self.BlessModule = self:GetOtherSubModule("Blessing")
  if self.BlessModule then
    self.OnReceivedBlessResultHandle = self.BlessModule:RegisterBlessSelectedSuccessedDelegate(self, self.OnReceivedBlessResult)
  end
  self.RelicModule = self:GetOtherSubModule("Relic")
  if self.RelicModule then
    self.OnReceivedRelicResultHandle = self.RelicModule:RegisterRelicSelectedSucceededDelegate(self, self.OnReceivedRelicResult)
  end
  self.GemModule = self:GetOtherSubModule("WantedPosterGemSystem")
  if self.GemModule then
    self.OnReceivedGemResultHandle = self.GemModule:RegisterGemSelectData_ResultDelegate(self, self.OnReceivedGemResult)
  end
end

function s_WP_WPRR_WantedPosterRandomReward_New:OnUnInitialize()
  self:UnInitializeIconLoader()
  if self.OnReceivedBlessResultHandle then
    self.BlessModule:UnRegisterBlessSelectedSuccessedDelegate(self.OnReceivedBlessResultHandle)
    self.OnReceivedBlessResultHandle = nil
  end
  if self.OnReceivedRelicResultHandle then
    self.RelicModule:UnRegisterRelicSelectedSucceededDelegate(self.OnReceivedRelicResultHandle)
    self.OnReceivedRelicResultHandle = nil
  end
  if self.OnReceivedGemResultHandle then
    self.GemModule:UnRegisterGemSelectData_ResultDelegate(self.OnReceivedGemResultHandle)
    self.OnReceivedGemResultHandle = nil
  end
end

function s_WP_WPRR_WantedPosterRandomReward_New:OnActive()
end

function s_WP_WPRR_WantedPosterRandomReward_New:OnClear(waitingList)
end

function s_WP_WPRR_WantedPosterRandomReward_New:OnReceivedBlessResult(bIsFinished)
  _SP.Logger.Log(" s_WP_WPRR_WantedPosterRandomReward_New:OnReceivedBlessResult", bIsFinished)
  self.bIsFinished = bIsFinished
  self.bWaitForCallBack = false
  self.Bless_Lua:OnReceivedResult()
end

function s_WP_WPRR_WantedPosterRandomReward_New:OnReceivedRelicResult(bIsFinished)
  _SP.Logger.Log(" s_WP_WPRR_WantedPosterRandomReward_New:OnReceivedRelicResult", bIsFinished)
  self.bIsFinished = bIsFinished
  self.bWaitForCallBack = false
  self.Relic_Lua:OnReceivedResult()
end

function s_WP_WPRR_WantedPosterRandomReward_New:OnReceivedGemResult(bIsFinished)
  _SP.Logger.Log(" s_WP_WPRR_WantedPosterRandomReward_New:OnReceivedGemResult", bIsFinished)
  self.bWaitForCallBack = false
  self.bIsFinished = bIsFinished
  self.Gem_Lua:OnReceivedResult()
end

function s_WP_WPRR_WantedPosterRandomReward_New:OnDelayEventEnd()
  self.ParentSubModule:OnEventEnd(self.bIsFinished)
end

function s_WP_WPRR_WantedPosterRandomReward_New:GetCanChooseItem()
  return not self.bConfirmRequestSent
end

function s_WP_WPRR_WantedPosterRandomReward_New:TrySelectReward(DataID)
  if not self.CurRewardID then
    return
  end
  if self.bWaitForCallBack then
    _SP.Logger.Log(" s_WP_WPRR_WantedPosterRandomReward_New:TrySelectReward - the request has send,please wait", self.bWaitForCallBack)
    return
  end
  _SP.Logger.Log(" s_WP_WPRR_WantedPosterRandomReward_New:TrySelectReward - WantedPosterRandomRewardType,CurRewardID,DataID", self.CurRewardType, self, self.CurRewardID, DataID)
  self.bWaitForCallBack = true
  self.bConfirmRequestSent = true
  if self.CurRewardType == _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Bless then
    self.BlessModule:ConfirmBlessingSelect(self.CurRewardID, DataID)
  elseif self.CurRewardType == _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Relic then
    self.RelicModule:ConfirmRelicSelect(self.CurRewardID, DataID)
  elseif self.CurRewardType == _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Gem then
    self.GemModule:Confirm_AddGem_SelectEvt(self.CurRewardID, DataID)
  end
end

function s_WP_WPRR_WantedPosterRandomReward_New:TryRefreshReward()
  local AwardModule = self:GetOtherSubModule("WantedPosterAward")
  if AwardModule and self.CurRewardID and self.CurUID then
    AwardModule:RefreshAward(self.CurUID, self.CurRewardID)
  end
end

function s_WP_WPRR_WantedPosterRandomReward_New:CheckIsRefreshReward(RewardInfo)
  if not RewardInfo then
    return false
  end
  if self.CurUID == RewardInfo.UID then
    self:OnSystemOpen(false, self.CurRewardType, RewardInfo)
    return true
  end
  return false
end

function s_WP_WPRR_WantedPosterRandomReward_New:OnSystemOpen(bNeedReOpen, WantedPosterRandomRewardType, ...)
  if bNeedReOpen then
    local CurActiveWidgetLua = self:GetCurActiveWidgetLua()
    if CurActiveWidgetLua then
      CurActiveWidgetLua:Close()
    end
  end
  self.CurRewardType = WantedPosterRandomRewardType
  local Args = {
    ...
  }
  self.DeActiveParams = Args
  local RewardInfo = Args[1]
  if not RewardInfo then
    _SP.Logger.LogWarn("s_WP_WPRR_WantedPosterRandomReward_New:OnSystemOpen RewardInfo is nil,WantedPosterRandomRewardType is %d", WantedPosterRandomRewardType)
    return
  end
  self.CurUID = RewardInfo.UID
  self.CurRewardID = RewardInfo.ID
  self.bWaitForCallBack = false
  self.bConfirmRequestSent = false
  self.bIsFinished = false
  self.ParentSubModule:SetBackgroundWidgetBindingValue("Btn_Confirm_bDisable", true)
  self.ParentSubModule:SetConfirmButtonDisable(true)
  if WantedPosterRandomRewardType == _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Bless then
    self.Bless_Lua:Open(RewardInfo)
  elseif WantedPosterRandomRewardType == _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Relic then
    self.Relic_Lua:Open(RewardInfo)
  elseif WantedPosterRandomRewardType == _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Gem then
    self.Gem_Lua:Open(RewardInfo)
  end
  _SP.Logger.LogFormat(" s_WP_WPRR_WantedPosterRandomReward_New:OnSystemOpen WantedPosterRandomRewardType %d,CurUID %d,CurRewardID %d", WantedPosterRandomRewardType, self.CurUID, self.CurRewardID)
end

function s_WP_WPRR_WantedPosterRandomReward_New:GetSystemDeActiveParams()
  return self.DeActiveParams
end

function s_WP_WPRR_WantedPosterRandomReward_New:OnConfirmButtonClicked()
  local CurActiveWidgetLua = self:GetCurActiveWidgetLua()
  if CurActiveWidgetLua then
    local DataID = CurActiveWidgetLua:GetCurSelectDataID()
    if DataID then
      self:TrySelectReward(DataID)
    end
  end
end

function s_WP_WPRR_WantedPosterRandomReward_New:OnRefreshButtonClicked()
  self:TryRefreshReward()
end

function s_WP_WPRR_WantedPosterRandomReward_New:GetCurActiveWidgetLua()
  if self.CurRewardType == _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Bless then
    return self.Bless_Lua
  elseif self.CurRewardType == _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Relic then
    return self.Relic_Lua
  elseif self.CurRewardType == _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Gem then
    return self.Gem_Lua
  end
end

function s_WP_WPRR_WantedPosterRandomReward_New:InitializeIconLoader()
  self.IconLoader = _SP.UIManager:CreateIconLoader("s_WP_WPRR_WantedPosterRandomReward_New")
end

function s_WP_WPRR_WantedPosterRandomReward_New:UnInitializeIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function s_WP_WPRR_WantedPosterRandomReward_New:LoadIcon(IconPath, LuaObject, Callback, ...)
  self.IconLoader:LoadIcon(IconPath, LuaObject, Callback, ...)
end

function s_WP_WPRR_WantedPosterRandomReward_New:LoadIconList(IconPathList, LuaObject, Callback, ...)
  self.IconLoader:LoadIconList(IconPathList, LuaObject, Callback, ...)
end

return s_WP_WPRR_WantedPosterRandomReward_New
