local c_UMG_WP_HilbertHUD_Item_Mobile = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_HilbertHUD_Item_Mobile:OnInitialize()
  self.MaxGemNum = 0
  self.MaxGemNumLoaded = false
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    self.AvatarGemListController = PlatformUIModule:GetWidgetController("WantedPoster_AvatarGemList", self.WidgetBP, true)
  end
  self.WantedPosterGemSystemModule = self:GetOtherSubModule("WantedPosterGemSystem")
  self.WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  local PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailModule then
    self.OnTmpTeamGemDataChangeHandle = PlayerDetailModule:RegisterOnTmpTeamGemDataChange(self, self.OnTmpTeamGemDataChange)
  end
  self.Bindid_EnterState = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
end

function c_UMG_WP_HilbertHUD_Item_Mobile:OnUnInitialize()
  if self.Bindid_EnterState then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.Bindid_EnterState)
    self.Bindid_EnterState = nil
  end
  if self.OnTmpTeamGemDataChangeHandle then
    local PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if PlayerDetailModule then
      PlayerDetailModule:UnRegisterOnTmpTeamGemDataChange(self.OnTmpTeamGemDataChangeHandle)
    end
    self.OnTmpTeamGemDataChangeHandle = nil
  end
  if self.AvatarGemListController then
    self.AvatarGemListController:Release()
    self.AvatarGemListController = nil
  end
end

function c_UMG_WP_HilbertHUD_Item_Mobile:OnShow()
  self:RefreshGemData()
end

function c_UMG_WP_HilbertHUD_Item_Mobile:OnHidden()
end

function c_UMG_WP_HilbertHUD_Item_Mobile:OnTmpTeamGemDataChange()
  self:RefreshGemData()
end

function c_UMG_WP_HilbertHUD_Item_Mobile:OnEnterWorldState(fromState, toState)
  self:RefreshGemData()
end

function c_UMG_WP_HilbertHUD_Item_Mobile:RefreshGemData()
  if not self.AvatarGemListController then
    return
  end
  if not self.MaxGemNumLoaded and self.WantedPosterGameplayModule then
    local WantedPosterID = self.WantedPosterGameplayModule:GetWantedPosterID() or 0
    if WantedPosterID > 0 then
      local Data = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, WantedPosterID)
      if Data and Data.WantedPosterID then
        local teamData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, Data.WantedPosterID)
        if teamData and teamData.GemLimit then
          self.MaxGemNum = teamData.GemLimit[1] or 0
          self.MaxGemNumLoaded = true
        end
      end
    end
  end
  local bShowGem = _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal
  local TeamGemData
  if self.WantedPosterGemSystemModule then
    local ok, data = pcall(function()
      return self.WantedPosterGemSystemModule:GetTmpTeamGemData_WantedPoster()
    end)
    if ok then
      TeamGemData = data
    end
  end
  local GemData = TeamGemData and TeamGemData[1] or nil
  self.AvatarGemListController:RefreshGemData(bShowGem, self.MaxGemNum, GemData)
end

return c_UMG_WP_HilbertHUD_Item_Mobile
