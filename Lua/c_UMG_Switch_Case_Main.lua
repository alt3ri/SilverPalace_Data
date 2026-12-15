local c_UMG_Switch_Case_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Switch_Case_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    StaticText_7 = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.CaseModule = _SP.ModuleManager.CurrentModule.SubModules.CaseModule
  self.CaseUIModule = _SP.ModuleManager.CurrentModule.SubModules.CaseUIModule
  self.CaseUISys = self.ParentSubModule.SubSystems.CaseUI
  self.CaseSys = self.CaseModule.SubSystems.Case
  self.CaseListButtonBindIDList = {}
  self.CaseList = {}
  self.CaseEntryWidgetMap = {}
  self.CurrentSelectedEntryWidget = nil
  self.EntryInitializedBindID = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Case.BP_OnEntryInitialized, self, self.OnCaseListEntryInitialized)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_Switch_Case_Main:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryInitializedBindID)
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Switch_Case_Main:OnShow()
  self:RefreshCaseList()
  self:ShowStaticText()
end

function c_UMG_Switch_Case_Main:OnHidden()
end

function c_UMG_Switch_Case_Main:RefreshCaseList()
  local CaseList = self.CaseUISys:GetCurrentCaseList()
  self.CaseList = CaseList
  self.CaseEntryWidgetMap = {}
  self.CurrentSelectedEntryWidget = nil
  self:ClearCaseListBind()
  self.WidgetBP.List_Case:BP_SetListItems(#CaseList)
  self.WidgetBP.List_Case:PlayAnimationByOrder(0.02)
end

function c_UMG_Switch_Case_Main:ClearCaseListBind()
  for EntryID, BindIDs in pairs(self.CaseListButtonBindIDList) do
    for _, BindID in ipairs(BindIDs) do
      _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
    end
  end
  self.CaseListButtonBindIDList = {}
end

function c_UMG_Switch_Case_Main:OnCaseListEntryInitialized(DelegateID, EntryID, EntryWidget)
  local CaseList = self.CaseList
  local index = EntryID + 1
  local CaseObj = CaseList[index]
  if not CaseObj then
    return
  end
  local CaseID = CaseObj.CaseID
  local CaseCfg = CaseObj.CaseUICfg
  EntryWidget.Txt_Case:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CaseCfg.NameID))
  self.IconLoader:LoadIcon(CaseCfg.CaseListIcon, self, self.OnLoadCaseIcon, EntryWidget, "Img_Case", "Case")
  self.CaseEntryWidgetMap[CaseID] = EntryWidget
  local CurrentCaseID = self.CaseUISys:GetCurrentCaseID()
  if CaseID == CurrentCaseID then
    self.CurrentSelectedEntryWidget = EntryWidget
    EntryWidget.Panel_Select:SetRenderOpacity(1.0)
  else
    EntryWidget.Panel_Select:SetRenderOpacity(0.0)
  end
  self.CaseListButtonBindIDList[EntryID] = {}
  local ClickedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EntryWidget.Button_Select.OnClicked, self, self.OnCaseListButtonClicked, CaseID, EntryWidget)
  local PressedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EntryWidget.Button_Select.OnPressed, self, self.OnCaseListButtonPressed, CaseID, EntryWidget)
  local ReleasedBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EntryWidget.Button_Select.OnReleased, self, self.OnCaseListButtonReleased, CaseID, EntryWidget)
  local HoveredBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EntryWidget.Button_Select.OnHovered, self, self.OnCaseListButtonHovered, CaseID, EntryWidget)
  local UnhoveredBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EntryWidget.Button_Select.OnUnhovered, self, self.OnCaseListButtonUnhovered, CaseID, EntryWidget)
  local bindList = self.CaseListButtonBindIDList[EntryID]
  bindList[#bindList + 1] = ClickedBindID
  bindList[#bindList + 1] = PressedBindID
  bindList[#bindList + 1] = ReleasedBindID
  bindList[#bindList + 1] = HoveredBindID
  bindList[#bindList + 1] = UnhoveredBindID
end

function c_UMG_Switch_Case_Main:OnCaseListButtonClicked(DelegateID, CaseID, EntryWidget)
end

function c_UMG_Switch_Case_Main:OnCaseListButtonPressed(DelegateID, CaseID, EntryWidget)
  EntryWidget:PlayAnimation(EntryWidget.Click)
  if self.CurrentSelectedEntryWidget and CaseID ~= self.CaseUISys:GetCurrentCaseID() then
    self.CurrentSelectedEntryWidget.Panel_Select:SetRenderOpacity(0.0)
  end
end

function c_UMG_Switch_Case_Main:OnCaseListButtonReleased(DelegateID, CaseID, EntryWidget)
  EntryWidget:PlayAnimation(EntryWidget.Select)
  EntryWidget.Panel_Select:SetRenderOpacity(1.0)
  self.CurrentSelectedEntryWidget = EntryWidget
  if CaseID ~= self.CaseUISys:GetCurrentCaseID() then
    self:SwitchBoard(CaseID)
  end
end

function c_UMG_Switch_Case_Main:OnCaseListButtonHovered(DelegateID, CaseID, EntryWidget)
  EntryWidget:PlayAnimation(EntryWidget.Hover)
end

function c_UMG_Switch_Case_Main:OnCaseListButtonUnhovered(DelegateID, CaseID, EntryWidget)
  EntryWidget:PlayAnimationReverse(EntryWidget.Hover)
end

function c_UMG_Switch_Case_Main:SwitchBoard(CaseID)
  self.ParentSubModule.Delegate_SwitchBoard:Broadcast(CaseID)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    local UMG_ClueBoardMain = self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardMain")
    if UMG_ClueBoardMain then
      UMG_ClueBoardMain:CloseCaseList()
    end
  end
end

function c_UMG_Switch_Case_Main:GetCurrentSelectedEntryWidget()
  return self.CurrentSelectedEntryWidget
end

function c_UMG_Switch_Case_Main:GetEntryWidgetByCaseID(CaseID)
  return self.CaseEntryWidgetMap[CaseID]
end

function c_UMG_Switch_Case_Main:OnLoadCaseIcon(IconObject, ImgWidget, ImgWidgetIconName)
  ImgWidget[ImgWidgetIconName]:SetBrushFromTexture(IconObject)
end

function c_UMG_Switch_Case_Main:ShowStaticText()
  self:SetWidgetLuaBindingLocalizedText("StaticText_7", 1101200008)
end

return c_UMG_Switch_Case_Main
