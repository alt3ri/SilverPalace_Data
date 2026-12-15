local c_UMG_Dungeon_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Dungeon_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Panel_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Victory_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Stage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Stage_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.Panel_Tip_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Panel_Victory_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Panel_Stage_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Text_Tip_Text = ""
  self.WidgetBinding.Txt_Stage_Text = ""
  self.DungeonModule = self:GetOtherSubModule("DungeonModule")
  self.DungeonUIDispatcher = self:GetOtherSubModule("DungeonUIDispatcher")
end

function c_UMG_Dungeon_Main:OnUnInitialize()
end

function c_UMG_Dungeon_Main:OnShow()
  _SP.Logger.Log("c_UMG_Dungeon_Main:OnShow")
  if self.DungeonModule and self.DungeonModule:IsAbyssType() then
    self.WidgetBinding.Panel_Stage_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Panel_Stage_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Dungeon_Main:OnHidden()
  self.WidgetBinding.Panel_Tip_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Panel_Victory_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBP:StopAllAnimations()
end

function c_UMG_Dungeon_Main:PlayStartInAnimation()
  _SP.Logger.Log("c_UMG_Dungeon_Main:PlayStartAnimation")
  if self.DungeonModule and self.DungeonModule:IsAbyssType() and self.DungeonUIDispatcher then
    local RoomInfo = self.DungeonUIDispatcher:GetCurAbyssRoomInfo()
    if RoomInfo then
      self.WidgetBinding.Txt_Stage_Text = "<_N_Highlight36_O>" .. tostring(RoomInfo.RoomIndex) .. "</>/" .. tostring(RoomInfo.MaxRoomIndex)
    end
  end
  self:SetStartTitleText()
  self.WidgetBinding.Panel_Tip_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Panel_Victory_Visibility = UE.ESlateVisibility.Collapsed
  self:StopAnimation("StartTitle_Disappear_Out")
  self:StopAnimation("Victory_In")
  self:StopAnimation("Victory_Out")
  self:PlayAnimation("StartTitle_Appear_In")
end

function c_UMG_Dungeon_Main:SetStartTitleText()
  if self.DungeonModule and self.DungeonModule:IsAbyssType() then
    self:SetWidgetLuaBindingLocalizedText("Text_Tip_Text", 1880000156)
    return
  end
  if self.DungeonModule and self.DungeonModule:GetRepeatableDungeonGameplaySystem():GetCurrentDungeonType() == _SP.DataManager.DataEnumTypeConfig.DungeonType.WorldLevelBoss then
    self:SetWidgetLuaBindingLocalizedText("Text_Tip_Text", 1010600091)
    return
  end
  if self.DungeonModule and self.DungeonModule:GetRepeatableDungeonGameplaySystem():GetCurrentDungeonType() == _SP.DataManager.DataEnumTypeConfig.DungeonType.CharacterTrial then
    self:SetWidgetLuaBindingLocalizedText("Text_Tip_Text", 1910000001)
    return
  end
  self:SetWidgetLuaBindingLocalizedText("Text_Tip_Text", 1010600002)
end

function c_UMG_Dungeon_Main:PlayVictoryInAnimation()
  _SP.Logger.Log("c_UMG_Dungeon_Main:PlayVictoryAnimation")
  self.WidgetBinding.Panel_Tip_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Panel_Victory_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  if self.DungeonModule and self.DungeonModule:IsAbyssType() then
    self:SetWidgetLuaBindingLocalizedText("Text_Tip_Text", 1880000157)
  else
    self:SetWidgetLuaBindingLocalizedText("Text_Tip_Text", 1010600004)
  end
  self:StopAnimation("StartTitle_Disappear_Out")
  self:StopAnimation("StartTitle_Appear_In")
  self:StopAnimation("Victory_Out")
  self:PlayAnimation("Victory_In")
end

function c_UMG_Dungeon_Main:StartTitle_Appear_In_OnAnimationEnd()
  self:PlayAnimation("StartTitle_Disappear_Out")
end

function c_UMG_Dungeon_Main:StartTitle_Disappear_Out_OnAnimationEnd()
  self.WidgetBinding.Panel_Tip_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_Dungeon_Main:Victory_In_OnAnimationEnd()
  self:PlayAnimation("Victory_Out")
end

function c_UMG_Dungeon_Main:Victory_Out_OnAnimationEnd()
  self.ParentSubModule:TryExitBattleEndAnimationSystem()
  self:SetWidgetLuaBindingValue("Panel_Victory_Visibility", UE.ESlateVisibility.Collapsed)
end

return c_UMG_Dungeon_Main
