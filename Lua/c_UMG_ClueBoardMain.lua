local SM_SP_Show = require("Module.MainModule_ScenarioPreview.SM_SP_Show.SM_SP_Show")
local c_UMG_ClueBoardMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local FSMClassPath = "Module/MainModule_BigWorld/SM_BW_CaseUI/ModuleSystem/FSM/lt_BW_CUI_FSM"

function c_UMG_ClueBoardMain:OnInitialize()
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] OnInitialize - \230\161\136\228\187\182\230\157\191\228\184\187\230\142\167\229\136\182\229\153\168\229\136\157\229\167\139\229\140\150\229\188\128\229\167\139")
  self.GeneratedVMBindInfo_ReadOnly = {
    StaticText_0 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Zoom_0 = _SP.CommonDefine.WidgetLuaBindingType.float,
    Zoom = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DetailDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LowLayerVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Stage_Visibilty = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SwichCaseBtnVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ClueBtnVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    StaticText_1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_3 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MaskVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.FSM = nil
  self.BoardController = nil
  self.bSwitchingBoard = false
  self.bCaselistIsShow = true
  self.CaseListButtonBindIDList = {}
  self.ClueDragBindIDList = {}
  self.NeedShowNodeTable = {}
  self.NeedShowNodeList = {}
  self.CaseModule = _SP.ModuleManager.CurrentModule.SubModules.CaseModule
  self.CaseUIModule = _SP.ModuleManager.CurrentModule.SubModules.CaseUIModule
  self.CaseUISys = self.ParentSubModule.SubSystems.CaseUI
  self.CaseSys = self.CaseModule.SubSystems.Case
  self.LastSidebarType = nil
  self.LastSidebarID = nil
  self.CurrentSidebarWidgetName = nil
  self.PendingStagePerformID = nil
  self.DynamicWidgetLoadHandles = {}
  self.ScenarioModule = self:GetOtherSubModule("ScenarioModule")
  if self.ScenarioModule then
    self.ScenarioSys = self.ScenarioModule:GetSubModuleSystem("ScenarioSys")
  end
  self.eNodeDirection = self.ParentSubModule.SubModuleConfig.eNodeDirection
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_ClueBoardMain:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, HandleIDList in pairs(self.DynamicWidgetLoadHandles or {}) do
    for _, HandleID in pairs(HandleIDList) do
      _SP.UIManager.UILoader:ReleaseLoadedAsset(HandleID)
    end
  end
  self.DynamicWidgetLoadHandles = {}
end

function c_UMG_ClueBoardMain:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, self.WidgetName)
  self.StateType = self.ParentSubModule.SubModuleConfig.StateType
  self.GamepadZoomState = self.ParentSubModule.SubModuleConfig.GamepadZoomState.None
  self.BindID_CaseUnlock = self.CaseModule.Delegate_CaseUnlock:Register(self, self.OnCaseUnlock)
  self.BindID_SwitchBoard = self.ParentSubModule.Delegate_SwitchBoard:Register(self, self.SwitchBoard)
  self.BindID_OpenBoardSidebar = self.ParentSubModule.Delegate_OpenBoardSidebar:Register(self, self.OpenSidebar)
  self.BindID_ToUIopState = self.ParentSubModule.Delegate_ToUIopState:Register(self, self.OnTurnToUIopState)
  self.BindID_AddBtnSelected = self.ParentSubModule.Delegate_AddBtnSelected:Register(self, self.OnAddBtnSelected)
  self.BindID_CluePutOnBoard = self.CaseModule.Delegate_CluePutOnBoard:Register(self, self.OnCluePutOnBoard)
  self.BindID_CaseUIUpdate = self.ParentSubModule.CaseUIUpdate:Register(self, self.OnCaseUIUpdate)
  self.Bind_Advance = self.CaseModule.Delegate_StageAdvance:Register(self, self.OnUIStageAdvance)
  self.BindID_EnterDramaState = self.ParentSubModule.Delegate_EnterDramaState:Register(self, self.OnEnterDramaState)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:InitFSM()
  self.IsStartState = true
  self:SwitchBoard(self:GetCurrentCaseID())
  self.WidgetBP.UMG_ClueBoard_Thinking_Btn:PlayAnimation(self.WidgetBP.UMG_ClueBoard_Thinking_Btn.Common_In)
  self:RefreshSwitchCaseBtnVisibility()
  self:ShowStaticText()
  self:AddOperation()
end

function c_UMG_ClueBoardMain:OnHidden()
  _SP.SPUtil.ShowMouseCursor(false, self.WidgetName)
  if self.FSM ~= nil then
    self.FSM:UnInitialize()
    self.FSM = nil
  end
  if self.bSidebarIsShow then
    self:CloseSidebar()
    self:SetWidgetLuaBindingValue("Panel_Stage_Visibilty", UE.ESlateVisibility.Collapsed)
  end
  if self.CaseUISys then
    self.CaseUISys:SetCurrentFocusedWidget(nil)
  end
  self.CaseModule.Delegate_CaseUnlock:UnRegister(self.BindID_CaseUnlock)
  self.ParentSubModule.Delegate_SwitchBoard:UnRegister(self.BindID_SwitchBoard)
  self.ParentSubModule.Delegate_OpenBoardSidebar:UnRegister(self.BindID_OpenBoardSidebar)
  self.ParentSubModule.Delegate_ToUIopState:UnRegister(self.BindID_ToUIopState)
  self.ParentSubModule.Delegate_AddBtnSelected:UnRegister(self.BindID_AddBtnSelected)
  self.CaseModule.Delegate_CluePutOnBoard:UnRegister(self.BindID_CluePutOnBoard)
  self.ParentSubModule.CaseUIUpdate:UnRegister(self.BindID_CaseUIUpdate)
  self.CaseModule.Delegate_StageAdvance:UnRegister(self.Bind_Advance)
  self.ParentSubModule.Delegate_EnterDramaState:UnRegister(self.BindID_EnterDramaState)
  _SP.UIManager:EnableInput("CaseUIAnimState")
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self:RemoveOperation()
end

function c_UMG_ClueBoardMain:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self:OnEnterGamepadOperation()
  else
    self:OnRemoveGamepadOperation()
  end
end

function c_UMG_ClueBoardMain:OnEnterGamepadOperation()
end

function c_UMG_ClueBoardMain:OnRemoveGamepadOperation()
end

function c_UMG_ClueBoardMain:InitFSM()
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] InitFSM - \229\188\128\229\167\139\229\136\157\229\167\139\229\140\150\231\138\182\230\128\129\230\156\186")
  self.FSM = _SP.MakeClass(FSMClassPath).New("CaseBoardFSM", self, self.StateType)
end

function c_UMG_ClueBoardMain:OnLoadImage(ImageObject, ImgWidget, ImgWidgetIconName)
  local ShowImage = ImgWidget[ImgWidgetIconName]
  ShowImage:SetBrushFromTexture(ImageObject, false)
end

function c_UMG_ClueBoardMain:OnLoadTexture(ImageObject, ImgWidget, ImgWidgetIconName)
  local ShowImage = ImgWidget[ImgWidgetIconName]
  local imageMaterial = ShowImage:GetDynamicMaterial()
  if imageMaterial then
    imageMaterial:SetTextureParameterValue("BaseTexture", ImageObject)
  end
end

function c_UMG_ClueBoardMain:GetCurrentCaseID()
  return self.CaseUISys:GetCurrentCaseID()
end

function c_UMG_ClueBoardMain:GetCaseWidgetName(CaseID)
  return "UMG_CaseBoard_Empty"
end

function c_UMG_ClueBoardMain:GetWidgetList(CaseWidgetName)
  local WidgetPath = self:GetCaseWidgetPath(CaseWidgetName)
  return {
    {
      WidgetName = CaseWidgetName,
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = WidgetPath,
      ZOrder = 0,
      LuaFile = "Module/MainModule_BigWorld/SM_BW_CaseUI/Controller/c_UMG_ClueBoardDynamic"
    }
  }
end

function c_UMG_ClueBoardMain:GetCaseWidgetPath(WidgetName)
  return string.format(self.ParentSubModule.SubModuleConfig.CaseBoardWidgetPath, WidgetName, WidgetName)
end

function c_UMG_ClueBoardMain:SwitchBoard(CaseID)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] SwitchBoard - \229\188\128\229\167\139\229\136\135\230\141\162\230\161\136\228\187\182\230\157\191,CaseID: %d", CaseID)
  if self.bSwitchingBoard then
    return
  end
  self.bSwitchingBoard = true
  local CaseWidgetName = self:GetCaseWidgetName(CaseID)
  local BoardController = self.ViewModel:GetWidgetLuaObject(CaseWidgetName)
  if BoardController then
    self:OnSwitchBoard(CaseID)
    self.FSM:ChangeState(self.StateType.UIOp)
    return
  end
  local WidgetList = self:GetWidgetList(CaseWidgetName)
  self.DynamicWidgetLoadHandles[CaseWidgetName] = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.ParentSubModule, WidgetList, CaseWidgetName, self, function(_, HandleID, LoadedAssestList)
    self:OnWidgetAssetLoaded(HandleID, LoadedAssestList, WidgetList, CaseID)
  end)
end

function c_UMG_ClueBoardMain:OnWidgetAssetLoaded(HandleID, LoadedAssetList, WidgetList, CaseID)
  _SP.UIManager.UILoader:CreateUserWidget_Dynamic({HandleID}, true, self.ParentSubModule, self.ParentSubModule:GetViewModel().ViewModelID, self, function()
    self:OnWidgetCreated(WidgetList, CaseID)
  end)
end

function c_UMG_ClueBoardMain:OnWidgetCreated(WidgetList, CaseID)
  if self.FSM then
    self:OnSwitchBoard(CaseID)
    self.FSM:SetBeginState(self.StateType.Start, CaseID)
  end
end

function c_UMG_ClueBoardMain:OnSwitchBoard(CaseID)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] OnSwitchBoard - \230\161\136\228\187\182\230\157\191\229\136\135\230\141\162\229\174\140\230\136\144,CaseID: %d", CaseID)
  self.bSwitchingBoard = false
  local OldCaseID = self.CaseUISys:GetCurrentCaseID()
  local CaseWidgetName = self:GetCaseWidgetName(OldCaseID)
  self.ViewModel:CloseWidget(CaseWidgetName)
  self.ParentSubModule:SetCurrentCaseID(CaseID)
  local CaseWidgetName = self:GetCaseWidgetName(CaseID)
  self.BoardController = self.ViewModel:GetWidgetLuaObject(CaseWidgetName)
  self.WidgetBP.Panel_ClueBoard:ClearChildren()
  _SP.UIUtil.AddFullChildToCanvas(self.BoardController.WidgetBP, self.WidgetBP.Panel_ClueBoard)
  self.ViewModel:OpenWidget(CaseWidgetName)
  self:CheckFirstOpenCase(CaseID)
  local CaseUIConfig = self.CaseUISys:GetCaseUIConfig(CaseID)
  if CaseUIConfig then
    self:SetWidgetLuaBindingLocalizedText("CaseName", CaseUIConfig.NameID)
    self:SetWidgetLuaBindingLocalizedText("DetailDesc", CaseUIConfig.DescID)
    self.IconLoader:LoadIcon(CaseUIConfig.BoardBGImg, self, self.OnLoadImage, self.WidgetBP, "Img_BG_Main", "ClueBoardMain")
  end
  self:RefreshClueBtnVisibility(CaseID)
end

function c_UMG_ClueBoardMain:Button_Quit_OnButtonClicked()
  if self.FSM and self.FSM.CurrentStateType == self.StateType.UIAnim then
    return
  end
  local CaseID = self:GetCurrentCaseID()
  local CaseWidgetName = self:GetCaseWidgetName(CaseID)
  self.ViewModel:CloseWidget(CaseWidgetName)
  self.ParentSubModule:TryExitClueBoardSystem()
  if self.bCaselistIsShow then
    self:CloseCaseList()
  end
end

function c_UMG_ClueBoardMain:OnExitKeyExecute()
  self:Button_Quit_OnButtonClicked()
end

function c_UMG_ClueBoardMain:Btn_Add_OnButtonClicked()
  if not self.BoardController or not self.BoardController.ZoomMgr then
    return
  end
  local ZoomMgr = self.BoardController.ZoomMgr
  local Delta = self.CaseUISys.AddAlphaDelta
  ZoomMgr:DoZoomInOut(Delta, UE.FVector2D(0.5, 0.5))
  self:UpdateZoom()
end

function c_UMG_ClueBoardMain:Btn_Minus_OnButtonClicked()
  if not self.BoardController or not self.BoardController.ZoomMgr then
    return
  end
  local ZoomMgr = self.BoardController.ZoomMgr
  local Delta = -self.CaseUISys.SubAlphaDelta
  ZoomMgr:DoZoomInOut(Delta, UE.FVector2D(0.5, 0.5))
  self:UpdateZoom()
end

function c_UMG_ClueBoardMain:Button_MindPalace_OnButtonClicked()
  local CaseID = self:GetCurrentCaseID()
  self.CaseModule:TravelToCaseMindPalace(CaseID)
end

function c_UMG_ClueBoardMain:UpdateZoom()
  if not self.BoardController or not self.BoardController.ZoomMgr then
    return
  end
  local ZoomMgr = self.BoardController.ZoomMgr
  self:SetWidgetLuaBindingValue("Zoom", ZoomMgr.Alpha)
  self:SetWidgetLuaBindingValue("Zoom_0", ZoomMgr.Alpha)
end

function c_UMG_ClueBoardMain:Button_CaseList_OnButtonClicked()
  if self.bSidebarIsShow then
    self:CloseSidebar()
  end
  if self.bCaselistIsShow then
    self:CloseCaseList()
  else
    self:OpenCaseList()
  end
end

function c_UMG_ClueBoardMain:Button_CaseList_OnButtonHovered()
  self:PlayAnimation("BtnSwitch_Hover")
end

function c_UMG_ClueBoardMain:Button_CaseList_OnButtonUnhovered()
  self:PlayAnimation("BtnSwitch_Hover", 0, 1, 1)
end

function c_UMG_ClueBoardMain:Button_CaseList_OnButtonPressed()
  self:PlayAnimation("BtnSwitch_Click")
end

function c_UMG_ClueBoardMain:Button_CaseList_OnButtonReleased()
  self:PlayAnimation("BtnSwitch_Click", 0, 1, 1)
end

function c_UMG_ClueBoardMain:OpenCaseList()
  self.bCaselistIsShow = true
  self.ViewModel:OpenWidget("UMG_Switch_Case_Main")
  local OperationListGamepad = {
    {DescID = 1101200023},
    {DescID = 1000012122},
    {DescID = 1010700007}
  }
  self.OperationController:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_ClueBoardMain:CloseCaseList()
  self.bCaselistIsShow = false
  self.ViewModel:CloseWidget("UMG_Switch_Case_Main")
  self:InitGamepadTip()
end

function c_UMG_ClueBoardMain:OpenSidebar(ID, Type)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] OpenSidebar - \230\137\147\229\188\128\228\190\167\232\190\185\230\160\143,ID: %s, Type: %d", tostring(ID), Type)
  self.bSidebarIsShow = true
  self:SetWidgetLuaBindingValue("Panel_Stage_Visibilty", UE.ESlateVisibility.SelfHitTestInvisible)
  local PopupBG = self.WidgetBP.UMG_CluBoard_Popup_BG
  if PopupBG then
    PopupBG:StopAnimation(PopupBG._Out)
    PopupBG:PlayAnimation(PopupBG._In)
  end
  local PanelData = self.ParentSubModule.SubModuleConfig.DetailsTypeToPanelData[Type]
  if not PanelData then
    _SP.Logger.LogError("[C_Case_UI][ClueBoardMain] OpenSidebar - \230\156\170\230\137\190\229\136\176\231\177\187\229\158\139 %d \229\175\185\229\186\148\231\154\132\233\157\162\230\157\191\230\149\176\230\141\174", Type)
    return
  end
  local WidgetName = PanelData.WidgetName
  local ExistingController = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if self.LastSidebarType == Type and ExistingController then
    self:MountSidebarWidget(ExistingController)
    self:UpdateSidebarData(ExistingController, ID, Type)
    self.ViewModel:OpenWidget(WidgetName)
    self.CurrentSidebarWidgetName = WidgetName
    return
  end
  if ExistingController then
    self:ClearSidebarWidget()
    self:MountSidebarWidget(ExistingController)
    self:UpdateSidebarData(ExistingController, ID, Type)
    self.ViewModel:OpenWidget(WidgetName)
    self.LastSidebarType = Type
    self.LastSidebarID = ID
    self.CurrentSidebarWidgetName = WidgetName
    return
  end
  local WidgetList = {PanelData}
  self.DynamicWidgetLoadHandles[WidgetName] = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.ParentSubModule, WidgetList, WidgetName, self, function(_, HandleID, LoadedAssetList)
    self:OnSidebarWidgetAssetLoaded(HandleID, LoadedAssetList, WidgetList, ID, Type)
  end)
end

function c_UMG_ClueBoardMain:ClearSidebarWidget()
  local PopupBG = self.WidgetBP.UMG_CluBoard_Popup_BG
  if PopupBG and PopupBG.NameSlot_Content then
    PopupBG.NameSlot_Content:ClearChildren()
  end
end

function c_UMG_ClueBoardMain:MountSidebarWidget(Controller)
  local PopupBG = self.WidgetBP.UMG_CluBoard_Popup_BG
  if PopupBG and PopupBG.NameSlot_Content then
    PopupBG.NameSlot_Content:AddChild(Controller.WidgetBP)
  else
    _SP.Logger.LogError("c_UMG_ClueBoardMain:MountSidebarWidget - \230\156\170\230\137\190\229\136\176UMG_CluBoard_Popup_BG.NameSlot_Content")
  end
end

function c_UMG_ClueBoardMain:UpdateSidebarData(Controller, ID, Type)
  local PopupBG = self.WidgetBP.UMG_CluBoard_Popup_BG
  if Type == self.ParentSubModule.SubModuleConfig.DetailsType.Clue then
    PopupBG.Txt_Clue:SetText("CLUE")
    local ClueCfg = self.CaseUISys.ClueCfgMap[ID]
    self.IconLoader:LoadIcon(ClueCfg.CardImagePath, self, self.OnLoadTexture, PopupBG, "Img_Clue_Icon_1", "ClueBoardMain")
    PopupBG.Switcher_Clue:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    PopupBG.Switcher_Clue:SetActiveWidgetIndex(1)
    if Controller.SetClueID then
      Controller:SetClueID(ID)
    end
  elseif Type == self.ParentSubModule.SubModuleConfig.DetailsType.Conclusion then
    PopupBG.Switcher_Clue:SetVisibility(UE.ESlateVisibility.Collapsed)
    PopupBG.Txt_Clue:SetText("CONCLUSION")
    if Controller.SetConclusionID then
      Controller:SetConclusionID(ID)
    end
  elseif Type == self.ParentSubModule.SubModuleConfig.DetailsType.Story then
    local CaseID = self.CaseUISys:GetCurrentCaseID()
    local CaseCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CaseUITable, CaseID)
    self.IconLoader:LoadIcon(CaseCfg.CaseListIcon, self, self.OnLoadTexture, PopupBG, "Img_Clue_Icon", "ClueBoardMain")
    PopupBG.Switcher_Clue:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    PopupBG.Switcher_Clue:SetActiveWidgetIndex(0)
    PopupBG.Txt_Clue:SetText("STORY")
  end
end

function c_UMG_ClueBoardMain:OnSidebarWidgetAssetLoaded(HandleID, LoadedAssetList, WidgetList, ID, Type)
  _SP.UIManager.UILoader:CreateUserWidget_Dynamic({HandleID}, true, self.ParentSubModule, self.ParentSubModule:GetViewModel().ViewModelID, self, function()
    self:OnSidebarWidgetCreated(WidgetList, ID, Type)
  end)
end

function c_UMG_ClueBoardMain:OnSidebarWidgetCreated(WidgetList, ID, Type)
  local PanelData = WidgetList[1]
  local WidgetName = PanelData.WidgetName
  local Controller = self.ViewModel:GetWidgetLuaObject(WidgetName)
  if not Controller then
    _SP.Logger.LogError("c_UMG_ClueBoardMain:OnSidebarWidgetCreated - \230\156\170\230\137\190\229\136\176\230\142\167\229\136\182\229\153\168 %s", WidgetName)
    return
  end
  self:ClearSidebarWidget()
  self:MountSidebarWidget(Controller)
  self.ViewModel:OpenWidget(WidgetName)
  self:UpdateSidebarData(Controller, ID, Type)
  self.LastSidebarType = Type
  self.LastSidebarID = ID
  self.CurrentSidebarWidgetName = WidgetName
end

function c_UMG_ClueBoardMain:CloseSidebar()
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] CloseSidebar - \229\133\179\233\151\173\228\190\167\232\190\185\230\160\143")
  self.bSidebarIsShow = false
  local PopupBG = self.WidgetBP.UMG_CluBoard_Popup_BG
  if PopupBG then
    PopupBG:StopAnimation(PopupBG._In)
    PopupBG:PlayAnimation(PopupBG._Out)
  end
  if self.CurrentSidebarWidgetName then
    self.ViewModel:CloseWidget(self.CurrentSidebarWidgetName)
    self.CurrentSidebarWidgetName = nil
  end
end

function c_UMG_ClueBoardMain:OnTurnToUIopState()
  _SP.Logger.LogFormat("c_UMG_ClueBoardMain:OnTurnToUIopState - \229\136\135\230\141\162\229\136\176UIOpState\230\168\161\229\188\143")
  self.FSM:ChangeState(self.StateType.UIOp)
end

function c_UMG_ClueBoardMain:Button_ClueList_OnButtonClicked()
  self.ParentSubModule:OnGuideAction("Clue_Step4")
  self:PlayAnimation("Clue_Select")
  local SelectedAddBtn = self.CaseUISys:GetSelectedAddBtn()
  if SelectedAddBtn then
    self.ParentSubModule.Delegate_AddBtnSelected:Broadcast(SelectedAddBtn)
  end
  if self.bCaselistIsShow then
    self:CloseCaseList()
  end
end

function c_UMG_ClueBoardMain:Button_ClueList_OnButtonHovered()
  self:PlayAnimation("Clue_Hover")
end

function c_UMG_ClueBoardMain:Button_ClueList_OnButtonUnhovered()
  self:PlayAnimation("Clue_Hover", 0, 1, 1)
end

function c_UMG_ClueBoardMain:Button_ClueList_OnButtonPressed()
  self:PlayAnimation("Clue_Click")
end

function c_UMG_ClueBoardMain:Button_ClueList_OnButtonReleased()
  self:PlayAnimation("Clue_Click", 0, 1, 1)
end

function c_UMG_ClueBoardMain:OpenClueDragMain()
  self.bClueDragMainIsShow = true
  self.ViewModel:OpenWidget("UMG_ClueDragMain")
end

function c_UMG_ClueBoardMain:CloseClueDragMain()
  self.bClueDragMainIsShow = false
  self.ViewModel:CloseWidget("UMG_ClueDragMain")
end

function c_UMG_ClueBoardMain:Slider_Settings_OnValueChanged(fValue)
  if not self.BoardController or not self.BoardController.ZoomMgr then
    return
  end
  local ZoomMgr = self.BoardController.ZoomMgr
  if math.abs(fValue - ZoomMgr.Alpha) < 1.0E-5 then
    return
  end
  if fValue > ZoomMgr.Alpha then
  else
  end
  ZoomMgr:SetAlphaAtLocation(fValue, {X = 0.5, Y = 0.5})
  self:SetWidgetLuaBindingValue("Zoom_0", ZoomMgr.Alpha)
  self:UpdateZoom()
end

function c_UMG_ClueBoardMain:CheckFirstOpenCase(CaseID)
  local IsFirstOpen = self.CaseUISys:IsFirstOpen(CaseID)
  if not IsFirstOpen then
    return
  end
  local PlayerParams = self.ScenarioSys.GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {
    self.CaseUISys:GetCaseUIConfig(CaseID).ScenarioID
  }
  PlayerParams.PlayReason = "ClueBoardMain:CheckFirstOpenCase"
  self.ScenarioSys:ControllerPlay(PlayerParams)
  self.FSM:ChangeState(self.StateType.FirstOpen)
end

function c_UMG_ClueBoardMain:OnCluePutOnBoard(CaseID, ClueID)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] OnCluePutOnBoard - \231\186\191\231\180\162\230\148\190\231\189\174\229\136\176\230\161\136\228\187\182\230\157\191,CaseID: %d, ClueID: %d", CaseID, ClueID)
  local ClueCfg = self.CaseUISys.ClueCfgMap[ClueID]
  if not ClueCfg then
    return
  end
  if ClueCfg.ScenarioID then
    local PlayerParams = self.ScenarioSys:GetPlayerParams()
    PlayerParams.ScenarioInstanceIDs = {
      ClueCfg.ScenarioID
    }
    PlayerParams.PlayReason = "ClueBoardMain:OnCluePutOnBoard"
    self.ScenarioSys:ControllerPlay(PlayerParams)
  end
end

function c_UMG_ClueBoardMain:OnCaseUnlock(CaseID)
  _SP.Logger.LogFormat("c_UMG_ClueBoardMain:OnCaseUnlock, CaseID = %d", CaseID)
  self:RefreshSwitchCaseBtnVisibility()
end

function c_UMG_ClueBoardMain:OnUIStageAdvance(CaseID, StageID)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] OnUIStageAdvance - UI\233\152\182\230\174\181\230\142\168\232\191\155,CaseID: %d, StageID: %d", CaseID, StageID)
  if self.CaseUISys:GetCurrentCaseID() ~= CaseID then
    return
  end
  local BoardController = self:GetCurrentBoardController()
  if not BoardController then
    return
  end
  local CaseObj = self.CaseModule:GetCaseData(CaseID)
  if not CaseObj then
    _SP.Logger.LogWarn("[C_Case_UI][ClueBoardMain] OnUIStageAdvance - \230\156\170\230\137\190\229\136\176\230\161\136\228\187\182\230\149\176\230\141\174,CaseID: %d", CaseID)
    return
  end
  local CaseStageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseStageTable)
  if not CaseStageTable or not CaseStageTable[StageID] then
    _SP.Logger.LogCfgError("C_CaseStageTable", nil, nil, "[C_Case_UI][ClueBoardMain] OnUIStageAdvance - \230\156\170\230\137\190\229\136\176\233\152\182\230\174\181\233\133\141\231\189\174,StageID: %d", StageID)
    return
  end
  local StageConfig = CaseStageTable[StageID]
  local StagePerformID = StageConfig.StagePerformID or nil
  if StagePerformID then
    self.PendingStagePerformID = StagePerformID
    _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] OnUIStageAdvance - \229\173\152\229\130\168StagePerformID: %d", StagePerformID)
  end
  local NewStageClueNodes = CaseObj:GetStageClueNodes()
  if not NewStageClueNodes then
    _SP.Logger.LogWarn("[C_Case_UI][ClueBoardMain] OnUIStageAdvance - \230\156\170\232\142\183\229\143\150\229\136\176\230\150\176\231\154\132\233\152\182\230\174\181\231\186\191\231\180\162\232\138\130\231\130\185")
  end
  local NewClueNodes = self.CaseUISys:GetNewClueNodes(NewStageClueNodes)
  if 0 == #NewClueNodes then
    _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] OnUIStageAdvance - \230\178\161\230\156\137\230\150\176\229\162\158\231\154\132\231\186\191\231\180\162\232\138\130\231\130\185")
  end
  local NewAddBtnList = {}
  for _, ClueID in ipairs(NewClueNodes) do
    local ClueObj = CaseObj.Clues[ClueID]
    if not ClueObj or ClueObj.ClueState ~= self.CaseSys.SubModuleConfig.ClueState.OnBoard then
      local AddButtonTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseConclusionAddButton)
      for AddBtnID, AddBtnData in pairs(AddButtonTable) do
        for _, RequiredClueID in ipairs(AddBtnData.ClueIDList) do
          if RequiredClueID == ClueID then
            NewAddBtnList[#NewAddBtnList + 1] = AddBtnID
            break
          end
        end
      end
    end
  end
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] OnUIStageAdvance - \230\150\176\229\162\158\231\186\191\231\180\162\232\138\130\231\130\185: [%s], \230\150\176\229\162\158AddBtn: [%s]", table.concat(NewClueNodes, ", "), table.concat(NewAddBtnList, ", "))
  self.CaseUISys:SaveOldStageClueNodes(NewStageClueNodes)
  local PreConclusionIDList = StageConfig.PreConclusionIDList or {}
  local ClueIDList = StageConfig.ClueIDList or {}
  local ConclusionIDList = StageConfig.ConclusionIDList or {}
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] OnUIStageAdvance - PreConclusionOnCluePutOnBoardIDList: %s, ClueIDList: %s, ConclusionIDList: %s, StagePerformID: %s", tostring(PreConclusionIDList), tostring(ClueIDList), tostring(ConclusionIDList), tostring(self.PendingStagePerformID))
  local StepList = {}
  local FirstLineList = {}
  local SecondLineList = {}
  if #PreConclusionIDList > 0 and #ClueIDList > 0 then
    for _, PreConclusionID in ipairs(PreConclusionIDList) do
      for _, ClueID in ipairs(ClueIDList) do
        local StartNodeID = self.CaseUISys:GetNodeByConclusionID(PreConclusionID)
        local EndNodeID = self.CaseUISys:GetNodeByClueID(ClueID)
        if StartNodeID and EndNodeID then
          local StartDotName = 0 == StartNodeID and "Post_Dot_MainStage" or "Post_Dot_" .. StartNodeID
          local StartDotWidget = BoardController:GetWidget(StartDotName)
          local EndDotName = "Pre_Dot_" .. EndNodeID
          local EndDotWidget = BoardController:GetWidget(EndDotName)
          if StartDotWidget and EndDotWidget then
            local LineAction = BoardController:DrawNodeLine(StartNodeID, EndNodeID, false, 2)
            if LineAction then
              table.insert(FirstLineList, {
                StartNodeID = StartNodeID,
                EndNodeID = EndNodeID,
                StartDotWidget = StartDotWidget,
                EndDotWidget = EndDotWidget,
                LineAction = LineAction
              })
            end
          end
        end
      end
    end
  end
  if #ClueIDList > 0 and #ConclusionIDList > 0 then
    for _, ClueID in ipairs(ClueIDList) do
      for _, ConclusionID in ipairs(ConclusionIDList) do
        local StartNodeID = self.CaseUISys:GetNodeByClueID(ClueID)
        local EndNodeID = self.CaseUISys:GetNodeByConclusionID(ConclusionID)
        if StartNodeID and EndNodeID then
          local StartDotName = "Post_Dot_" .. StartNodeID
          local StartDotWidget = BoardController:GetWidget(StartDotName)
          local EndDotName = "Pre_Dot_" .. EndNodeID
          local EndDotWidget = BoardController:GetWidget(EndDotName)
          if StartDotWidget and EndDotWidget then
            local LineAction = BoardController:DrawNodeLine(StartNodeID, EndNodeID, false, 2)
            if LineAction then
              table.insert(SecondLineList, {
                StartNodeID = StartNodeID,
                EndNodeID = EndNodeID,
                StartDotWidget = StartDotWidget,
                EndDotWidget = EndDotWidget,
                LineAction = LineAction
              })
            end
          end
        end
      end
    end
  end
  if #FirstLineList > 0 then
    local StartDotSet = {}
    local StartDotActions = {}
    for _, LineData in ipairs(FirstLineList) do
      local DotKey = tostring(LineData.StartNodeID)
      if not StartDotSet[DotKey] then
        StartDotSet[DotKey] = true
        local StartAnimationAction = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.AnimationActionPath).New(LineData.StartDotWidget, "", false)
        table.insert(StartDotActions, StartAnimationAction)
      end
    end
    if #StartDotActions > 0 then
      table.insert(StepList, StartDotActions)
    end
    local LineActions = {}
    local EndNodeIDList = {}
    for _, LineData in ipairs(FirstLineList) do
      table.insert(LineActions, LineData.LineAction)
      local bExists = false
      for _, ExistingID in ipairs(EndNodeIDList) do
        if ExistingID == LineData.EndNodeID then
          bExists = true
          break
        end
      end
      if not bExists then
        table.insert(EndNodeIDList, LineData.EndNodeID)
      end
    end
    if #LineActions > 0 then
      if BoardController.ZoomMgr then
        local InterpTime = self.CaseUISys.LineExtendTime
        local EndPointWidgetList = {}
        for _, EndNodeID in ipairs(EndNodeIDList) do
          local EndDotName = "Pre_Dot_" .. EndNodeID
          local EndDotWidget = BoardController.WidgetBP[EndDotName]
          if EndDotWidget then
            table.insert(EndPointWidgetList, EndDotWidget)
          end
        end
        if #EndPointWidgetList > 1 then
          local CameraMoveAction = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.CameraMoveActionPath).New(BoardController.ZoomMgr, nil, InterpTime, EndPointWidgetList)
          table.insert(LineActions, CameraMoveAction)
        elseif 1 == #EndPointWidgetList then
          local CameraMoveAction = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.CameraMoveActionPath).New(BoardController.ZoomMgr, EndPointWidgetList[1], InterpTime)
          table.insert(LineActions, CameraMoveAction)
        end
      end
      table.insert(StepList, LineActions)
    end
    local EndDotSet = {}
    local EndDotActions = {}
    for _, LineData in ipairs(FirstLineList) do
      if not EndDotSet[LineData.EndNodeID] then
        EndDotSet[LineData.EndNodeID] = true
        local EndAnimationAction = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.AnimationActionPath).New(LineData.EndDotWidget, "", false)
        table.insert(EndDotActions, EndAnimationAction)
      end
    end
    if #EndDotActions > 0 then
      table.insert(StepList, EndDotActions)
    end
  end
  if #SecondLineList > 0 then
    local StartDotSet = {}
    local StartDotActions = {}
    for _, LineData in ipairs(SecondLineList) do
      if not StartDotSet[LineData.StartNodeID] then
        StartDotSet[LineData.StartNodeID] = true
        local StartAnimationAction = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.AnimationActionPath).New(LineData.StartDotWidget, "", false)
        table.insert(StartDotActions, StartAnimationAction)
      end
    end
    if #StartDotActions > 0 then
      table.insert(StepList, StartDotActions)
    end
    local LineActions = {}
    local EndNodeIDList = {}
    for _, LineData in ipairs(SecondLineList) do
      table.insert(LineActions, LineData.LineAction)
      local bExists = false
      for _, ExistingID in ipairs(EndNodeIDList) do
        if ExistingID == LineData.EndNodeID then
          bExists = true
          break
        end
      end
      if not bExists then
        table.insert(EndNodeIDList, LineData.EndNodeID)
      end
    end
    if #LineActions > 0 then
      if BoardController.ZoomMgr then
        local InterpTime = self.CaseUISys.LineExtendTime
        local EndPointWidgetList = {}
        for _, EndNodeID in ipairs(EndNodeIDList) do
          local EndDotName = "Pre_Dot_" .. EndNodeID
          local EndDotWidget = BoardController:GetWidget(EndDotName)
          if EndDotWidget then
            table.insert(EndPointWidgetList, EndDotWidget)
          end
        end
        if #EndPointWidgetList > 1 then
          local CameraMoveAction = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.CameraMoveActionPath).New(BoardController.ZoomMgr, nil, InterpTime, EndPointWidgetList)
          table.insert(LineActions, CameraMoveAction)
        elseif 1 == #EndPointWidgetList then
          local CameraMoveAction = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.CameraMoveActionPath).New(BoardController.ZoomMgr, EndPointWidgetList[1], InterpTime)
          table.insert(LineActions, CameraMoveAction)
        end
      end
      table.insert(StepList, LineActions)
    end
    local EndDotSet = {}
    local EndDotActions = {}
    for _, LineData in ipairs(SecondLineList) do
      if not EndDotSet[LineData.EndNodeID] then
        EndDotSet[LineData.EndNodeID] = true
        local EndAnimationAction = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.AnimationActionPath).New(LineData.EndDotWidget, "", false)
        table.insert(EndDotActions, EndAnimationAction)
      end
    end
    if #EndDotActions > 0 then
      table.insert(StepList, EndDotActions)
    end
  end
  if #ConclusionIDList > 0 then
    local NodeDisplayActions = {}
    local NodeWidgetList = {}
    for _, ConclusionID in ipairs(ConclusionIDList) do
      local NodeID = self.CaseUISys:GetNodeByConclusionID(ConclusionID)
      if NodeID then
        local NodeName = "Node_" .. NodeID
        local NodeWidget = BoardController:GetWidget(NodeName)
        if NodeWidget then
          local NodeAnimationAction = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.AnimationActionPath).New(NodeWidget, "Common_In", false, "Conclusion", ConclusionID, BoardController)
          table.insert(NodeDisplayActions, NodeAnimationAction)
          if NodeWidget.Btn_ClickArea then
            table.insert(NodeWidgetList, NodeWidget.Btn_ClickArea)
          end
        end
      end
    end
    if #NodeDisplayActions > 0 then
      if BoardController.ZoomMgr and #NodeWidgetList > 0 then
        local InterpTime = self.CaseUISys.LineExtendTime
        local CameraMoveAction = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.CameraMoveActionPath).New(BoardController.ZoomMgr, NodeWidgetList[1], InterpTime)
        table.insert(NodeDisplayActions, CameraMoveAction)
      end
      table.insert(StepList, NodeDisplayActions)
    end
  end
  if #NewAddBtnList > 0 then
    local AddBtnDisplayActions = {}
    local AddBtnWidgetList = {}
    for _, AddBtnID in ipairs(NewAddBtnList) do
      local AddBtnName = "Node_" .. AddBtnID
      local AddBtnWidget = BoardController:GetWidget(AddBtnName)
      if AddBtnWidget then
        local AddBtnAnimationAction = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.AnimationActionPath).New(AddBtnWidget, "_In", false, "AddBtn", AddBtnID, BoardController)
        table.insert(AddBtnDisplayActions, AddBtnAnimationAction)
        if AddBtnWidget.Btn_ClickArea then
          table.insert(AddBtnWidgetList, AddBtnWidget.Btn_ClickArea)
        end
      end
    end
    if #AddBtnDisplayActions > 0 then
      if BoardController.ZoomMgr and #AddBtnWidgetList > 0 then
        local InterpTime = self.CaseUISys.LineExtendTime
        local CameraMoveAction = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.CameraMoveActionPath).New(BoardController.ZoomMgr, AddBtnWidgetList[1], InterpTime)
        table.insert(AddBtnDisplayActions, CameraMoveAction)
      end
      table.insert(StepList, AddBtnDisplayActions)
    end
  end
  if #NewClueNodes > 0 then
    local ClueNodeDisplayActions = {}
    for _, ClueID in ipairs(NewClueNodes) do
      local NodeID = self.CaseUISys:GetNodeByClueID(ClueID)
      if NodeID then
        local NodeName = "Node_" .. NodeID
        local NodeWidget = BoardController:GetWidget(NodeName)
        if NodeWidget then
          local NodeAnimationAction = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.AnimationActionPath).New(NodeWidget, "Common_In", false, "Clue", ClueID, BoardController)
          table.insert(ClueNodeDisplayActions, NodeAnimationAction)
        end
      end
    end
    if #ClueNodeDisplayActions > 0 then
      table.insert(StepList, ClueNodeDisplayActions)
    end
  end
  if 0 == #NewAddBtnList then
    local SelectedAddBtn = self.CaseUISys:GetSelectedAddBtn()
    if SelectedAddBtn then
      local AddBtnName = "Node_" .. SelectedAddBtn
      local AddBtnWidget = BoardController:GetWidget(AddBtnName)
      if AddBtnWidget and AddBtnWidget.Btn_ClickArea and BoardController.ZoomMgr then
        local InterpTime = self.CaseUISys.LineExtendTime
        local CameraMoveAction = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.CameraMoveActionPath).New(BoardController.ZoomMgr, AddBtnWidget.Btn_ClickArea, InterpTime)
        table.insert(StepList, {CameraMoveAction})
        _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] OnUIStageAdvance - \230\178\161\230\156\137\230\150\176\231\154\132AddBtn,\231\167\187\229\138\168\229\136\176\229\183\178\233\128\137\228\184\173\231\154\132AddBtn: %d", SelectedAddBtn)
      else
        _SP.Logger.LogWarn("[C_Case_UI][ClueBoardMain] OnUIStageAdvance - \229\183\178\233\128\137\228\184\173\231\154\132AddBtn %d \231\154\132Widget\228\184\141\229\173\152\229\156\168\230\136\150\230\151\160\230\149\136", SelectedAddBtn)
      end
    end
  end
  if #StepList > 0 then
    self.FSM:ChangeState(self.StateType.UIAnim, StepList)
  elseif self.PendingStagePerformID then
    local PerformID = self.PendingStagePerformID
    self.PendingStagePerformID = nil
    _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] OnUIStageAdvance - \230\178\161\230\156\137UIAnim\229\138\168\228\189\156,\231\155\180\230\142\165\232\191\155\229\133\165\230\188\148\229\135\186\231\138\182\230\128\129,\230\188\148\229\135\186ID: %d", PerformID)
    if self.ParentSubModule.Delegate_EnterDramaState then
      self.ParentSubModule.Delegate_EnterDramaState:Broadcast(PerformID)
    end
  end
  self:RefreshClueBtnVisibility(CaseID)
end

function c_UMG_ClueBoardMain:AddNeedLinkLineList(StartNodeID, EndNodeID, eNodeDirection)
  local BoardController = self:GetCurrentBoardController()
  if BoardController.LineNodeMap[StartNodeID] and BoardController.LineNodeMap[StartNodeID][EndNodeID] or BoardController.LineNodeMap[EndNodeID] and BoardController.LineNodeMap[EndNodeID][StartNodeID] then
    return
  end
  for _, LineData in ipairs(self.NeedLinkLineList) do
    if LineData[1] == StartNodeID and LineData[2] == EndNodeID then
      return
    end
  end
  self.NeedLinkLineList[#self.NeedLinkLineList + 1] = {
    StartNodeID,
    EndNodeID,
    eNodeDirection
  }
  self.NeedLinkLineCount = self.NeedLinkLineCount + 1
end

function c_UMG_ClueBoardMain:ShowNodeList()
  for _, NodeID in ipairs(self.NeedShowNodeList) do
    self.BoardController:ShowNode(NodeID)
  end
end

function c_UMG_ClueBoardMain:ShowNodeTable()
  for NodeID, NodeData in pairs(self.NeedShowNodeTable) do
    if NodeData.NodeType == "Clue" then
      self.BoardController:ShowClueNode(NodeData.ClueID)
    elseif NodeData.NodeType == "Conclusion" then
      self.BoardController:ShowConclusionNode(NodeData.ConclusionID)
    end
  end
end

function c_UMG_ClueBoardMain:GetCurrentBoardController()
  return self.BoardController
end

function c_UMG_ClueBoardMain:OnAddBtnSelected(AddBtnID)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] OnAddBtnSelected - AddBtn\232\162\171\233\128\137\228\184\173: %d", AddBtnID)
  if self.FSM and self.FSM.CurrentStateType == self.StateType.DragClue then
    return
  end
  if self.FSM then
    _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] OnAddBtnSelected - \229\136\135\230\141\162\229\136\176\231\186\191\231\180\162\230\139\150\230\139\189\231\138\182\230\128\129")
    self.FSM:ChangeState(self.StateType.DragClue)
  end
end

function c_UMG_ClueBoardMain:OnCaseUIUpdate(DeltaTime)
  self.FSM:UpdateFSM(DeltaTime)
end

function c_UMG_ClueBoardMain:RefreshSwitchCaseBtnVisibility()
  if not self.CaseSys then
    _SP.Logger.LogWarn("[C_Case_UI][ClueBoardMain] RefreshSwitchCaseBtnVisibility - CaseSys\228\184\186\231\169\186")
    return
  end
  local CaseID = self:GetCurrentCaseID()
  local SameTypeCount = self.CaseSys:CountUnlockedCasesOfType(CaseID)
  local Vis = SameTypeCount > 1 and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] RefreshSwitchCaseBtnVisibility CaseID=%s \229\144\140\231\177\187\229\158\139\230\161\136\228\187\182\230\149\176=%d -> %s", tostring(CaseID), SameTypeCount, SameTypeCount > 1 and "\230\152\190\231\164\186" or "\233\154\144\232\151\143")
  self:SetWidgetLuaBindingValue("SwichCaseBtnVisibility", Vis)
end

function c_UMG_ClueBoardMain:OnEnterDramaState(PerformID)
  _SP.Logger.LogFormat("[C_Case_UI][ClueBoardMain] OnEnterDramaState - \232\191\155\229\133\165\229\137\167\230\131\133\231\138\182\230\128\129,\229\137\167\230\131\133ID: %d", PerformID)
  self.CaseUISys:SetCurrentPerformID(PerformID)
  if self.FSM then
    self.FSM:ChangeState(self.StateType.Drama)
  end
end

function c_UMG_ClueBoardMain:RefreshClueBtnVisibility(CaseID)
  if not CaseID then
    _SP.Logger.LogWarn("[C_Case_UI][ClueBoardMain] RefreshClueBtnVisibility - CaseID\228\184\186\231\169\186")
    return
  end
  local CaseObj = self.CaseModule:GetCaseData(CaseID)
  if not CaseObj then
    _SP.Logger.LogWarn("[C_Case_UI][ClueBoardMain] RefreshClueBtnVisibility - \230\156\170\230\137\190\229\136\176\230\161\136\228\187\182\230\149\176\230\141\174,CaseID: %d", CaseID)
    return
  end
  local IsFinished = CaseObj:IsFinished()
  if IsFinished then
    self:SetWidgetLuaBindingValue("ClueBtnVisibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("ClueBtnVisibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_ClueBoardMain:ShowStaticText()
  self:SetWidgetLuaBindingLocalizedText("StaticText_0", 1101200001)
  self:SetWidgetLuaBindingLocalizedText("StaticText_1", 1101200007)
  self:SetWidgetLuaBindingLocalizedText("StaticText_2", 1101200003)
  self:SetWidgetLuaBindingLocalizedText("StaticText_3", 1101200003)
end

function c_UMG_ClueBoardMain:AddOperation()
end

function c_UMG_ClueBoardMain:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  self:InitGamepadTip()
end

function c_UMG_ClueBoardMain:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_ClueBoardMain:InitGamepadTip()
  if not self.OperationController then
    return
  end
  local OperationListGamepad = {
    {DescID = 1101200020},
    {DescID = 1010700007},
    {DescID = 1000012122}
  }
  self.OperationController:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_ClueBoardMain:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if self.bSidebarIsShow then
      if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
        local SidebarWidget = self.ViewModel:GetWidgetBlueprintObject(self.CurrentSidebarWidgetName)
        if SidebarWidget then
          _SP.UIUtil.SPScrollBoxNavigationHappened(SidebarWidget.SPScrollBox_Content, UIInputEvent.AxisValue)
        end
        return true
      end
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LT then
      self.GamepadZoomState = self.ParentSubModule.SubModuleConfig.GamepadZoomState.LT
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RT then
      self.GamepadZoomState = self.ParentSubModule.SubModuleConfig.GamepadZoomState.RT
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
      self:Button_ClueList_OnButtonClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Menu then
      self:Button_CaseList_OnButtonClicked()
      return true
    end
  else
    self.GamepadZoomState = self.ParentSubModule.SubModuleConfig.GamepadZoomState.None
  end
  return false
end

function c_UMG_ClueBoardMain:OnExitKeyExecute()
  if self.bSidebarIsShow then
    self:CloseSidebar()
  elseif self.bCaselistIsShow then
    self:CloseCaseList()
  else
    self:Button_Quit_OnButtonClicked()
  end
  return true
end

return c_UMG_ClueBoardMain
