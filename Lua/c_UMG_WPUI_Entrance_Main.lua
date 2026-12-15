local c_UMG_WPUI_Entrance_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_Entrance_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Enter_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self.ParentSubModule.SubSystems.WantedPosterEntranceUISystem
  self.TeamSystem = self.ParentSubModule.SubSystems.WantedPosterEntranceTeamSystem
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_AreaInfo : PlayerDetailDataModule is nil")
    return
  end
  self.CharacterDataSystem = PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.CharacterDataSystem then
    _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_AreaInfo : CharacterDataSystem is nil")
    return
  end
end

function c_UMG_WPUI_Entrance_Main:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_WPUI_Entrance_Main:BindDragDelegate()
  self:UnbindDragDelegate()
  self.DelegateHandle_OnDragStart = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DragRegion.OnDragStart, self, self.OnDragStart)
  self.DelegateHandle_OnDragEnd = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DragRegion.OnDragEnd, self, self.OnDragEnd)
  self.DelegateHandle_OnDragJudgeFail = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.DragRegion.OnDragJudgeFail, self, self.OnDragJudgeFail)
end

function c_UMG_WPUI_Entrance_Main:UnbindDragDelegate()
  if self.DelegateHandle_OnDragStart then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_OnDragStart)
  end
  if self.DelegateHandle_OnDragEnd then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_OnDragEnd)
  end
  if self.DelegateHandle_OnDragJudgeFail then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateHandle_OnDragJudgeFail)
  end
  self.DelegateHandle_OnDragStart = nil
  self.DelegateHandle_OnDragEnd = nil
  self.DelegateHandle_OnDragJudgeFail = nil
end

function c_UMG_WPUI_Entrance_Main:OnShow()
  self:InitAnim()
  self:InitStaticTrans()
  self:InitDynamicPanels()
  self:BindDragDelegate()
  self.ViewModel:OpenWidget("UMG_WPUI_Entrance_Panel")
end

function c_UMG_WPUI_Entrance_Main:OnHidden()
  self:UnbindDragDelegate()
end

function c_UMG_WPUI_Entrance_Main:InitAnim()
  if not self.UISystem.hasSwitchShowInfo then
    self:SetWidgetLuaBindingValue("CanvasPanel_Enter_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:PlayAnimation("Connect_In")
  else
    self:SetWidgetLuaBindingValue("CanvasPanel_Enter_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_WPUI_Entrance_Main:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1910000052)
end

function c_UMG_WPUI_Entrance_Main:InitDynamicPanels()
  local MainName = "UMG_WPUI_Entrance_Panel"
  local MainLuaObject = self.ViewModel:GetWidgetLuaObject(MainName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP[MainName], self.WidgetBP, self.ControllerID, MainLuaObject.WidgetBP, MainLuaObject.ControllerID)
  MainName = "UMG_WPUI_Entrance_AreaInfo"
  MainLuaObject = self.ViewModel:GetWidgetLuaObject(MainName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP[MainName], self.WidgetBP, self.ControllerID, MainLuaObject.WidgetBP, MainLuaObject.ControllerID)
  MainName = "UMG_WPUI_Entrance_RoleList"
  MainLuaObject = self.ViewModel:GetWidgetLuaObject(MainName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP[MainName], self.WidgetBP, self.ControllerID, MainLuaObject.WidgetBP, MainLuaObject.ControllerID)
  MainName = "UMG_WPUI_Entrance_MultipleTeam"
  MainLuaObject = self.ViewModel:GetWidgetLuaObject(MainName)
  self.MutipleTeamController = MainLuaObject
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_MultipleTeam, self.WidgetBP, self.ControllerID, MainLuaObject.WidgetBP, MainLuaObject.ControllerID)
end

function c_UMG_WPUI_Entrance_Main:RefreshCanDragInSlot()
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  local CanDragInSlotTable = self.UISystem:GetCanDragInSlotTable()
  for i = 1, 4 do
    if not CanDragInSlotTable[i] then
      CanDragInSlotTable[i] = {}
    end
    for j = 1, 3 do
      local gemWidget = self.WidgetBP[table.concat({
        "Slot_",
        i,
        "_",
        j
      })]
      if gemWidget then
        if CanDragInSlotTable[i][j] and true == CanDragInSlotTable[i][j] then
          self:SetWidgetLuaBindingValue(table.concat({
            "Slot_",
            i,
            "_",
            j,
            "_Img_Drag_Visibility"
          }), UE.ESlateVisibility.SelfHitTestInvisible)
        else
          self:SetWidgetLuaBindingValue(table.concat({
            "Slot_",
            i,
            "_",
            j,
            "_Img_Drag_Visibility"
          }), UE.ESlateVisibility.Collapsed)
        end
      end
    end
  end
end

function c_UMG_WPUI_Entrance_Main:OnPressedDragWidget(RoleID, DragDirection)
  local DragWidget = self.WidgetBP.DragRegion:GetDragInWidget()
  if not DragWidget then
    return
  end
  if not self.CharacterDataSystem then
    return
  end
  if not RoleID or 0 == RoleID then
    return
  end
  DragWidget.Wgs_Add:SetActiveWidgetIndex(1)
  local roleBaseInfo = self.CharacterDataSystem:GetCharacterBaseInfo(RoleID)
  if not roleBaseInfo then
    return
  end
  local HeadIconPath = _SP.UIManager.UIIconManager:GetCharacterHeadIcon(roleBaseInfo.character_id)
  if HeadIconPath then
    self.IconLoader:LoadIcon(HeadIconPath, self, self.OnLoadMaterialIcon, DragWidget.Img_Avatar, "BaseTexture")
  end
  local RareType = roleBaseInfo.Rare_Type
  if RareType == _SP.DataManager.DataEnumTypeConfig.ItemRare.Purple then
    DragWidget.WidgetSwitcher_Quality:SetActiveWidgetIndex(0)
  elseif RareType == _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold then
    DragWidget.WidgetSwitcher_Quality:SetActiveWidgetIndex(1)
  end
  DragWidget.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.DragRegion:SetDragDirection(DragDirection)
  self.WidgetBP.DragRegion:StartJudgeDrag()
end

function c_UMG_WPUI_Entrance_Main:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  if not ImgWidgetM then
    return
  end
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_WPUI_Entrance_Main:OnDragStart()
  _SP.Logger.LogFormat("c_UMG_WPUI_Entrance_Main:OnDragStart !!!")
  self.UISystem:SetInDragMode(true)
end

function c_UMG_WPUI_Entrance_Main:OnDragEnd()
  _SP.Logger.LogFormat("c_UMG_WPUI_Entrance_Main:OnDragEnd !!!")
  self.UISystem:DragInCharacter()
  self.UISystem:SetInDragMode(false)
  if self.MutipleTeamController then
    self.MutipleTeamController:OnRefreshTeam()
  end
end

function c_UMG_WPUI_Entrance_Main:OnDragJudgeFail()
  _SP.Logger.LogFormat("c_UMG_WPUI_Entrance_Main:OnDragJudgeFail !!!")
end

function c_UMG_WPUI_Entrance_Main:SetDragFromIconInCharacterSlot(bShow, characterIndex, slot)
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  local Widget = self.WidgetBP[table.concat({
    "Slot_",
    characterIndex,
    "_",
    slot
  })]
  if Widget then
    if bShow then
      self:SetWidgetLuaBindingValue(table.concat({
        "Slot_",
        characterIndex,
        "_",
        slot,
        "_Image_Mask_Visibility"
      }), UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue(table.concat({
        "Slot_",
        characterIndex,
        "_",
        slot,
        "_Image_Mask_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function c_UMG_WPUI_Entrance_Main:SetDragFromIconInBag(bShow, GemID)
  if 2 == self.UISystem.CurInputDeviceType then
    return
  end
  local isFindGem, Index = self.UISystem:GetGemInBagIndexByGemID(GemID)
  if isFindGem then
    local ChildWidget = self.WidgetBP.Unifall_Activator:GetEntryWidgetFromItem(Index - 1)
    if ChildWidget then
      if bShow then
        ChildWidget.Image_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
      else
        ChildWidget.Image_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
  end
end

return c_UMG_WPUI_Entrance_Main
