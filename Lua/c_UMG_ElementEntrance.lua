local c_UMG_ElementEntrance = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ElementEntrance:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Element_Vis_Deactive = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Vis_Active = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Text_Name = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Element_Vis_Deactive = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Float_Opacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    GamepadVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.TeamUISystem = self.ParentSubModule.SubSystems.TeamUISystem
  self.RefreshPanelHandle = self.TeamUISystem.OnEventRefreshPanel:Register(self, self.RefreshTeamInfo)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_ElementEntrance : PlayerDetailDataModule is nil")
    return
  end
  self.PlayerDetailSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("c_UMG_ElementEntrance : PlayerDetailSystem is nil")
    return
  end
  self.UniFallViewListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.View_Element.BP_OnEntryInitialized, self, self.OnEntryInitialized)
end

function c_UMG_ElementEntrance:OnUnInitialize()
  if self.TeamUISystem.OnEventRefreshPanel then
    self.TeamUISystem.OnEventRefreshPanel:UnRegister(self.RefreshPanelHandle)
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewListHandle)
end

function c_UMG_ElementEntrance:OnShow()
  self:RefreshTeamInfo()
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Element_Vis_Tip", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("Element_Text_Name", 1700001001)
  self:SetWidgetLuaBindingValue("Element_Float_Opacity", 1)
end

function c_UMG_ElementEntrance:OnHidden()
end

function c_UMG_ElementEntrance:RefreshTeamInfo()
  local TeamData = self.TeamUISystem:GetPreviewTeamInfo()
  if not TeamData then
    self.WidgetBP.View_Element:BP_SetListItems(0)
    self:SetWidgetLuaBindingValue("Element_Vis_Active", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Element_Vis_Deactive", UE.ESlateVisibility.SelfHitTestInvisible)
    return
  end
  local bIsEmpty = true
  self.CharacterIDs = {}
  for i = 1, 4 do
    if TeamData.Characters[i] and 0 ~= TeamData.Characters[i] then
      bIsEmpty = false
      self.CharacterIDs[#self.CharacterIDs + 1] = TeamData.Characters[i]
    end
  end
  if bIsEmpty then
    self.WidgetBP.View_Element:BP_SetListItems(0)
    self:SetWidgetLuaBindingValue("Element_Vis_Active", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Element_Vis_Deactive", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Element_Vis_Active", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Element_Vis_Deactive", UE.ESlateVisibility.Collapsed)
    local TempElement = {}
    local ElementEnum = _SP.DeepCopyTable(_SP.DataManager.DataEnumTypeConfig.ElementType, {})
    for _, v in pairs(ElementEnum) do
      TempElement[v] = {Num = 0, Priority = v}
    end
    for _, InstID in pairs(self.CharacterIDs) do
      local RoleInfo = self.PlayerDetailSystem:GetCharacterBaseInfo(InstID)
      local ElementType = RoleInfo.Element_Type
      if TempElement[ElementType] then
        TempElement[ElementType].Num = TempElement[ElementType].Num + 1
      else
        _SP.Logger.LogWarn("c_UMG_ElementEntrance :  CharacterIDs is error")
      end
    end
    self.ElementTable = {}
    for k, v in pairs(TempElement) do
      if v.Num > 0 then
        self.ElementTable[#self.ElementTable + 1] = v
      end
    end
    table.sort(self.ElementTable, function(a, b)
      if a.Num == b.Num then
        return a.Priority < b.Priority
      else
        return a.Num > b.Num
      end
    end)
    self.WidgetBP.View_Element:BP_SetListItems(#self.ElementTable)
  end
end

function c_UMG_ElementEntrance:OnEntryInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local Info = self.ElementTable[TableIndex]
  if Info.Priority > 0 then
    local ElementConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, Info.Priority)
    if ElementConfig then
      Widget.TextBlock_Level:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if ElementConfig.Color then
        local LinearColor = _SP.UIUtil.HexToFLinearColor(ElementConfig.Color .. "FF")
        Widget.Image_ElementIcon:SetColorAndOpacity(LinearColor)
      end
      if ElementConfig.ElementIcon then
        self.IconLoader:LoadIcon(ElementConfig.ElementIcon, self, self.OnListLoadIcon, self.WidgetBP.View_Element, TableIndex, "Image_ElementIcon")
      end
    end
  elseif 0 == Info.Priority then
    local LinearColor = _SP.UIUtil.HexToFLinearColor("#FFFFFFFF")
    Widget.Image_ElementIcon:SetColorAndOpacity(LinearColor)
    Widget.TextBlock_Level:SetVisibility(UE.ESlateVisibility.Collapsed)
    local TempPath = "/Game/UI/Common/Atlas/Icon/Character/CharacterElement/icon_character_element_Silver.icon_character_element_Silver"
    self.IconLoader:LoadIcon(TempPath, self, self.OnListLoadIcon, self.WidgetBP.View_Element, TableIndex, "Image_ElementIcon")
  end
  local LevelStrMap = {
    [0] = "I",
    [1] = "I",
    [2] = "III",
    [3] = "V",
    [4] = "V"
  }
  local LevelStr = LevelStrMap[Info.Num] or "I"
  Widget.TextBlock_Level:SetText(LevelStr)
end

function c_UMG_ElementEntrance:OnLoadFinished(DeleID, Img, Widget)
  if Widget and Img then
    Widget.Image_ElementIcon:SetBrushFromTexture(Img)
  end
end

function c_UMG_ElementEntrance:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_ElementEntrance:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if false == bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RS then
    self:Btn_OnClicked()
    return true
  end
  return false
end

function c_UMG_ElementEntrance:Btn_OnClicked()
  _SP.SystemFunctionController:SwitchMutexGroup("ElementAbnormalShow", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenElementAbnormal", self.CharacterIDs, false)
end

function c_UMG_ElementEntrance:Btn_OnPressed()
  self:SetWidgetLuaBindingValue("Element_Float_Opacity", 0.6)
end

function c_UMG_ElementEntrance:Btn_OnReleased()
  self:SetWidgetLuaBindingValue("Element_Float_Opacity", 1)
end

return c_UMG_ElementEntrance
