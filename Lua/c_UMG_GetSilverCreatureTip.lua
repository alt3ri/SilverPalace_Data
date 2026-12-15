local c_UMG_GetSilverCreatureTip = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GetSilverCreatureTip:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SilverCreature_Quality = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SilverCreatureName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SilverCreatureDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SilverCreatureBtnTip = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SilverCreature_Vis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SilverCreatureBtnTip_Vis = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.GetPreciousItemTipSystem = self:GetSubModuleSystem("PreciousItemGet")
  self.Info = {}
  self:SetWidgetLuaBindingValue("SilverCreature_Vis", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("SilverCreatureBtnTip", 1000012147)
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_GetSilverCreatureTip:OnUnInitialize()
  if self.IconLoad then
    self.IconLoad:UnInitializeIconLoader()
    self.IconLoad = nil
  end
end

function c_UMG_GetSilverCreatureTip:OnShow()
  self:SetInfo(self.Info)
end

function c_UMG_GetSilverCreatureTip:OnLoadData(TipInfo)
  local Info = {}
  if TipInfo.OldCreature and -1 ~= TipInfo.OldCreature then
    Info.OldItemData = TipInfo.OldCreature
    Info.bAutoCompose = true
  end
  local SilverCreatureModule = self:GetOtherSubModule("SilverCreatureSystem")
  local SilverCreatureDataSystem
  if SilverCreatureModule then
    SilverCreatureDataSystem = SilverCreatureModule:GetSubModuleSystem("SCData")
  end
  local TableData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SilverCreatureUITable)
  if not TableData or not SilverCreatureDataSystem then
    Info = nil
    return
  end
  local Status = SilverCreatureDataSystem:GetSCDataByBindID(TipInfo.Creature)
  if not Status then
    Info = nil
    _SP.Logger.LogWarn("s_CSM_IP_PreciousItemGet:OnPreciousCreatureToShow can not Get CreatureID %d Status", TipInfo.Creature)
    return
  end
  local RaceID = Status.ID
  local Name = ""
  local Desc = ""
  local Rare = Status.quality
  local CreatureName = _SP.MultiLanguageManager:GetLanguageTransData(TableData[RaceID].Name)
  local AttributeList = SilverCreatureDataSystem:GetSCShowAttributesByBindID(TipInfo.Creature)
  local bAutoCompose = Info.bAutoCompose
  if not bAutoCompose then
    local parts = {
      _SP.MultiLanguageManager:GetLanguageTransData(1000012134),
      Status.level,
      "  ",
      CreatureName
    }
    Name = table.concat(parts)
    for key, Attribute in pairs(AttributeList) do
      if 102 == Attribute.ID then
        Desc = Attribute.ShowName .. "  " .. Attribute.Value
        break
      end
    end
  else
    local OldCreatureData = Info.OldItemData
    local OldRaceID = OldCreatureData.SCData.ID
    local OldCreatureName = _SP.MultiLanguageManager:GetLanguageTransData(TableData[OldRaceID].Name)
    local NameParts = {
      OldCreatureName,
      _SP.MultiLanguageManager:GetLanguageTransData(1900999011)
    }
    Name = table.concat(NameParts)
    local DescParts = {
      _SP.MultiLanguageManager:GetLanguageTransData(1000012134),
      Status.level,
      "  ",
      CreatureName
    }
    Desc = table.concat(DescParts)
  end
  Info.Name = Name
  Info.Desc = Desc
  Info.Rare = Rare
  Info.Creature = TipInfo.Creature
  Info.Type = self.ParentSubModule.SubModuleConfig.PreciousItemType.Creature
  self.Info = Info
  local SCInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SilverCreatureUITable, RaceID)
  if SCInfo and SCInfo.IconPath then
    self.IconLoad:LoadIcon(SCInfo.IconPath, self, self.OnImageLoadedFinish)
  end
end

function c_UMG_GetSilverCreatureTip:OnImageLoadedFinish(Image)
  self.Info.Image = Image
  self.GetPreciousItemTipSystem:OnLoadDataFinished()
end

function c_UMG_GetSilverCreatureTip:OnHidden()
end

function c_UMG_GetSilverCreatureTip:SetInfo(Info)
  self.ViewModel:OpenWidget(self.WidgetName)
  self.Info = Info
  self:SetWidgetLuaBindingValue("SilverCreatureName", Info.Name)
  self:SetWidgetLuaBindingValue("SilverCreatureDesc", Info.Desc)
  self:SetWidgetLuaBindingValue("SilverCreature_Quality", Info.Rare - 1)
  self:SetWidgetLuaBindingValue("SilverCreature_Vis", UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Image_Item:SetBrushFromTexture(self.Info.Image)
  self:PlayAnimation("GetItem_In")
  self:SetWidgetLuaBindingValue("SilverCreatureBtnTip_Vis", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("SilverCreatureBtnTip_Vis", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_GetSilverCreatureTip:OnInterfaceDetail()
  _SP.SystemFunctionController:SwitchMutexGroup("SilverCreatureUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "CreatureID", self.Info.Creature, false)
end

function c_UMG_GetSilverCreatureTip:Button_Item_OnButtonClicked()
  self:OnInterfaceDetail()
  self:StopAnimation("GetItem_Hover")
  self:PlayAnimation("GetItem_Click")
end

function c_UMG_GetSilverCreatureTip:Button_Item_OnButtonHovered()
  self:PlayAnimation("GetItem_Hover")
end

function c_UMG_GetSilverCreatureTip:Button_Item_OnButtonUnhovered()
  self:StopAnimation("GetItem_Hover")
end

function c_UMG_GetSilverCreatureTip:AutoCompose_In_OnAnimationEnd()
  self.GetPreciousItemTipSystem:StartIdle()
  self:TryRegisterShowIdleEnd()
end

function c_UMG_GetSilverCreatureTip:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
      self:Button_Item_OnButtonClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Y then
      self:Button_Item_OnButtonClicked()
      return true
    end
  end
  return false
end

return c_UMG_GetSilverCreatureTip
