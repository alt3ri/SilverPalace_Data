local lt_MUI_IconState_BigWorldEnemy = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_Base")
local SPUILib = UE.USPUIFunctionLibrary

function lt_MUI_IconState_BigWorldEnemy:InitState()
  self:SetAndLoadIcon(self.IconObject:GetIconImage())
  self:RefreshNum()
  self:RegisterTrackNumChangeListener()
end

function lt_MUI_IconState_BigWorldEnemy:RefreshNum()
  local Widget = self.Widget
  if not Widget or not Widget.Txt_Num then
    return
  end
  local BigWorldEnemyModule = self:GetBigWorldEnemyModule()
  if not BigWorldEnemyModule then
    return
  end
  local Num = BigWorldEnemyModule:GetBigWorldEnemyCountByTagID(self.TagInfo.TagID) or 0
  if Num > 0 and Widget.Panel_Num then
    SPUILib.SetWidgetVisibility(Widget.Panel_Num, UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Txt_Num:SetText(tostring(Num))
  elseif Widget.Panel_Num then
    SPUILib.SetWidgetVisibility(Widget.Panel_Num, UE.ESlateVisibility.Collapsed)
  end
end

function lt_MUI_IconState_BigWorldEnemy:RegisterTrackNumChangeListener()
  local Widget = self.Widget
  if not Widget or not Widget.Txt_Num then
    return
  end
  local BigWorldEnemyModule = self:GetBigWorldEnemyModule()
  if not BigWorldEnemyModule then
    return
  end
  self.NumChangeBindID = BigWorldEnemyModule:RegisterOnBigWorldEnemyCountChange(self, self.OnBigWorldEnemyCountChange)
end

function lt_MUI_IconState_BigWorldEnemy:GetBigWorldEnemyModule()
  return _SP.ModuleManager.CurrentModule:GetSubModule("BigWorldEnemyTrack")
end

function lt_MUI_IconState_BigWorldEnemy:OnBigWorldEnemyCountChange(MonsterNavID, Count)
  if MonsterNavID ~= self.TagInfo.TagID then
    return
  end
  self:RefreshNum()
end

function lt_MUI_IconState_BigWorldEnemy:OnDestroy()
  if self.NumChangeBindID then
    local BigWorldEnemyModule = self:GetBigWorldEnemyModule()
    if BigWorldEnemyModule then
      BigWorldEnemyModule:UnRegisterOnBigWorldEnemyCountChange(self.NumChangeBindID)
    end
    self.NumChangeBindID = nil
  end
end

return lt_MUI_IconState_BigWorldEnemy
