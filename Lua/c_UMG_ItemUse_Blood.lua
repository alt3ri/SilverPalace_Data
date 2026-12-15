local c_UMG_ItemUse_Blood = _SP.MakeClass("Module/CommonSubModule/SubModule_ItemUse/Controller/c_UMG_ItemUse_Base")
local Visible = UE.ESlateVisibility.SelfHitTestInvisible

function c_UMG_ItemUse_Blood:OpenHPFullConfirmDialog(RoleID)
  local PlayerDetailDataModule = self.ParentSubModule:GetPlayerDetailDataModule()
  if not PlayerDetailDataModule then
    return
  end
  local RoleNames = {}
  if self.DataSystem:IsShowTeam() then
    for RoleIndex, TeamRoleID in ipairs(self.DataSystem:GetRoleList()) do
      local HPData = self.DataSystem:GetRoleHPData(RoleIndex)
      if HPData and HPData.Current == HPData.Max then
        RoleNames[#RoleNames + 1] = PlayerDetailDataModule:GetCharacterName(TeamRoleID)
      end
    end
  else
    RoleNames[1] = PlayerDetailDataModule:GetCharacterName(RoleID)
  end
  self.DataSystem:OpenLimitConfirmDialog({
    ContentID = 1019900005,
    ContentParam = table.concat(RoleNames, "\227\128\129"),
    LuaObject = self,
    ConfirmCallBack = self.UseItem,
    CancelCallBack = self.OnClickCancel
  })
end

function c_UMG_ItemUse_Blood:IsShowHPPreview()
  return true
end

function c_UMG_ItemUse_Blood:OnConfirm()
  local DataSystem = self.DataSystem
  local ItemData = DataSystem:GetItemData()
  if DataSystem:IsShowTeam() then
    for RoleIndex, RoleID in ipairs(DataSystem:GetRoleList()) do
      local HPData = DataSystem:GetRoleHPData(RoleIndex)
      if HPData and HPData.Current == HPData.Max then
        self:OpenHPFullConfirmDialog(RoleID)
        return
      end
    end
    self:UseItem()
    return
  end
  local RoleIndex = DataSystem:GetSelectedRoleIndex()
  local RoleID = DataSystem:GetRoleList()[RoleIndex]
  local HPData = DataSystem:GetRoleHPData(RoleIndex)
  if not RoleID or not HPData then
    return
  end
  local PlayerDetailDataModule = self.ParentSubModule:GetPlayerDetailDataModule()
  local Popup = self.ParentSubModule:GetPopupModule()
  local RoleName = PlayerDetailDataModule and PlayerDetailDataModule:GetCharacterName(RoleID) or ""
  if ItemData and 1 == ItemData.Revive then
    if HPData.Current > 0 then
      if Popup then
        Popup:ShowToastWidgetByID(1010700129, nil, RoleName)
      end
      return
    end
    self:UseItem()
  elseif HPData.Current <= 0 then
    if Popup then
      Popup:ShowToastWidgetByID(1010700128, nil, RoleName)
    end
  elseif HPData.Current == HPData.Max then
    self:OpenHPFullConfirmDialog(RoleID)
  else
    self:UseItem()
  end
end

function c_UMG_ItemUse_Blood:OnPlaySuccessEffect()
  local DataSystem = self.DataSystem
  local RoleListWidget = self.WidgetBP.UniFallView_Item
  if not RoleListWidget then
    return
  end
  for RoleIndex = 1, #DataSystem:GetRoleList() do
    local ShouldPlay = DataSystem:IsShowTeam() or RoleIndex == DataSystem:GetSelectedRoleIndex()
    local Widget = RoleListWidget:GetEntryWidgetFromItem(RoleIndex - 1)
    if Widget and ShouldPlay and DataSystem:IsRoleTargetValid(RoleIndex) then
      Widget.NiagaraSystemWidget_HP:SetVisibility(Visible)
      Widget:PlayAnimation(Widget.HPAnim)
      Widget.NiagaraSystemWidget_HP:ActivateSystem(true)
    end
  end
end

return c_UMG_ItemUse_Blood
