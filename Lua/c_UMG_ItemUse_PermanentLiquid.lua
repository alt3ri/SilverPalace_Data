local c_UMG_ItemUse_PermanentLiquid = _SP.MakeClass("Module/CommonSubModule/SubModule_ItemUse/Controller/c_UMG_ItemUse_Base")
local Visible = UE.ESlateVisibility.SelfHitTestInvisible
local Collapsed = UE.ESlateVisibility.Collapsed
local UltimateRecoverAnimationDuration = 0.5

function c_UMG_ItemUse_PermanentLiquid:OpenEnergyFullConfirmDialog(RoleID)
  local PlayerDetailDataModule = self.ParentSubModule:GetPlayerDetailDataModule()
  if not PlayerDetailDataModule then
    return
  end
  self.DataSystem:OpenLimitConfirmDialog({
    ContentID = 1019900006,
    ContentParam = PlayerDetailDataModule:GetCharacterName(RoleID),
    LuaObject = self,
    ConfirmCallBack = self.UseItem,
    CancelCallBack = self.OnClickCancel
  })
end

function c_UMG_ItemUse_PermanentLiquid:CachePendingUltimateRecoverAnimations()
  self.PendingUltimateRecoverAnimations = nil
  local DataSystem = self.DataSystem
  local Animations = {}
  for RoleIndex, RoleID in ipairs(DataSystem:GetRoleList()) do
    local ShouldRecover = DataSystem:IsShowTeam() or RoleIndex == DataSystem:GetSelectedRoleIndex()
    if ShouldRecover then
      local StartPercent, TargetPercent = DataSystem:GetRoleEnergyPreviewPercents(RoleIndex)
      if StartPercent and StartPercent < TargetPercent then
        Animations[RoleIndex] = {
          RoleIndex = RoleIndex,
          RoleID = RoleID,
          StartPercent = StartPercent,
          TargetPercent = TargetPercent
        }
      end
    end
  end
  if next(Animations) then
    self.PendingUltimateRecoverAnimations = Animations
  end
end

function c_UMG_ItemUse_PermanentLiquid:StartUltimateRecoverAnimation()
  local Animations = self.PendingUltimateRecoverAnimations
  self.PendingUltimateRecoverAnimations = nil
  self:StopUltimateRecoverAnimation()
  if not Animations then
    return
  end
  self.UltimateRecoverAnimations = Animations
  self.UltimateRecoverAnimationElapsed = 0
  self.UltimateRecoverTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnUltimateRecoverAnimationTick)
  self:OnUltimateRecoverAnimationTick(0)
end

function c_UMG_ItemUse_PermanentLiquid:OnUltimateRecoverAnimationTick(DeltaTime)
  local Animations = self.UltimateRecoverAnimations
  if not Animations then
    self:StopUltimateRecoverAnimation()
    return
  end
  self.UltimateRecoverAnimationElapsed = self.UltimateRecoverAnimationElapsed + (DeltaTime or 0)
  local Alpha = math.min(self.UltimateRecoverAnimationElapsed / UltimateRecoverAnimationDuration, 1)
  local RoleListWidget = self.WidgetBP.UniFallView_Item
  if RoleListWidget then
    for _, Animation in pairs(Animations) do
      local Widget = RoleListWidget:GetEntryWidgetFromItem(Animation.RoleIndex - 1)
      if Widget and self.RoleEntryMap[Widget] == Animation.RoleIndex and self.DataSystem:GetRoleList()[Animation.RoleIndex] == Animation.RoleID then
        local CurrentMaterial = Widget.UMG_Bag_Ultimate_Item.Image_UltimateCD:GetDynamicMaterial()
        if CurrentMaterial then
          local Percent = Animation.StartPercent + (Animation.TargetPercent - Animation.StartPercent) * Alpha
          CurrentMaterial:SetScalarParameterValue("Percent", Percent)
        end
      end
    end
  end
  if Alpha >= 1 then
    self:StopUltimateRecoverAnimation()
    self:RefreshAllRoleEntries()
  end
end

function c_UMG_ItemUse_PermanentLiquid:StopUltimateRecoverAnimation()
  if self.UltimateRecoverTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.UltimateRecoverTickHandle)
    self.UltimateRecoverTickHandle = nil
  end
  self.UltimateRecoverAnimations = nil
  self.UltimateRecoverAnimationElapsed = nil
end

function c_UMG_ItemUse_PermanentLiquid:RefreshRoleUltimate(Widget, RoleIndex, ElementType)
  c_UMG_ItemUse_PermanentLiquid.Super.RefreshRoleUltimate(self, Widget, RoleIndex, ElementType)
  local DataSystem = self.DataSystem
  local IsSelected = DataSystem:IsShowTeam() or DataSystem:GetSelectedRoleIndex() == RoleIndex
  Widget.UMG_Bag_Ultimate_Item.Image_Arrow:SetVisibility(IsSelected and Visible or Collapsed)
end

function c_UMG_ItemUse_PermanentLiquid:IsShowUltimatePreview()
  return true
end

function c_UMG_ItemUse_PermanentLiquid:OnConfirm()
  local DataSystem = self.DataSystem
  if DataSystem:IsShowTeam() then
    for _, RoleID in ipairs(DataSystem:GetRoleList()) do
      local EnergyData = DataSystem:GetRoleEnergyData(RoleID)
      if EnergyData and EnergyData.Current == EnergyData.Max then
        self:OpenEnergyFullConfirmDialog(RoleID)
        return
      end
    end
    self:UseItem()
    return
  end
  local RoleIndex = DataSystem:GetSelectedRoleIndex()
  local RoleID = DataSystem:GetRoleList()[RoleIndex]
  local EnergyData = RoleID and DataSystem:GetRoleEnergyData(RoleID)
  if not RoleID or not EnergyData then
    return
  end
  if not DataSystem:IsRoleTargetValid(RoleIndex) then
    local PlayerDetailDataModule = self.ParentSubModule:GetPlayerDetailDataModule()
    local RoleName = PlayerDetailDataModule and PlayerDetailDataModule:GetCharacterName(RoleID) or ""
    local Popup = self.ParentSubModule:GetPopupModule()
    if Popup then
      Popup:ShowToastWidgetByID(1010700128, nil, RoleName)
    end
  elseif EnergyData.Current == EnergyData.Max then
    self:OpenEnergyFullConfirmDialog(RoleID)
  else
    self:UseItem()
  end
end

function c_UMG_ItemUse_PermanentLiquid:OnPlaySuccessEffect()
  self:CachePendingUltimateRecoverAnimations()
  local DataSystem = self.DataSystem
  local RoleListWidget = self.WidgetBP.UniFallView_Item
  if RoleListWidget then
    for RoleIndex = 1, #DataSystem:GetRoleList() do
      local ShouldPlay = DataSystem:IsShowTeam() or RoleIndex == DataSystem:GetSelectedRoleIndex()
      local Widget = RoleListWidget:GetEntryWidgetFromItem(RoleIndex - 1)
      if Widget and ShouldPlay and DataSystem:IsRoleTargetValid(RoleIndex) then
        Widget.UMG_Bag_Ultimate_Item.Image_UltimateCD_Fx:SetVisibility(Visible)
        Widget.UMG_Bag_Ultimate_Item:PlayAnimation(Widget.UMG_Bag_Ultimate_Item.EnergyAnim)
      end
    end
  end
  self:StartUltimateRecoverAnimation()
end

function c_UMG_ItemUse_PermanentLiquid:StopAllRoleEffects()
  c_UMG_ItemUse_PermanentLiquid.Super.StopAllRoleEffects(self)
  self:StopUltimateRecoverAnimation()
end

function c_UMG_ItemUse_PermanentLiquid:IsPlayingSuccessEffect()
  return self.UltimateRecoverTickHandle ~= nil or c_UMG_ItemUse_PermanentLiquid.Super.IsPlayingSuccessEffect(self)
end

return c_UMG_ItemUse_PermanentLiquid
