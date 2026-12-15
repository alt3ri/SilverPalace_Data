local c_UMG_StoryDetails = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_StoryDetails:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CaseName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Stage_PopUp_Swticher_Index = _SP.CommonDefine.WidgetLuaBindingType.int32,
    StaticText_10 = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.CaseModule = _SP.ModuleManager.CurrentModule.SubModules.CaseModule
  self.CaseUISys = self.ParentSubModule.SubSystems.CaseUI
  self.BindInitialized = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Stage.BP_OnEntryInitialized, self, self.OnListStageInitialized)
  self.BindIDList = {}
end

function c_UMG_StoryDetails:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.BindInitialized)
end

function c_UMG_StoryDetails:OnShow()
  self:ShowStaticText()
  self.PerformList = {}
  local CurrentCaseID = self.CaseUISys:GetCurrentCaseID()
  self.CaseData = self.CaseModule:GetCaseData(CurrentCaseID)
  local CaseOpenPerform = self.CaseUISys:GetCaseOpenPerform(CurrentCaseID)
  if CaseOpenPerform then
    self.PerformList[#self.PerformList + 1] = CaseOpenPerform
  end
  local UnlockStage, _ = self.CaseData:RefreshCaseInfo()
  for k, v in pairs(UnlockStage) do
    local PerformCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CasePerform, v.StagePerformID)
    self.PerformList[#self.PerformList + 1] = PerformCfg
  end
  if #self.PerformList > 0 then
    self:SetWidgetLuaBindingValue("Stage_PopUp_Swticher_Index", 0)
    self:ClearBind()
    self.WidgetBP.List_Stage:BP_SetListItems(#self.PerformList)
  else
    self:SetWidgetLuaBindingValue("Stage_PopUp_Swticher_Index", 1)
  end
  self:UpdateGamepadTip(true)
end

function c_UMG_StoryDetails:OnListStageInitialized(DelegateID, Index, Widget)
  local NameText = _SP.MultiLanguageManager:GetLanguageTransData(1101200010)
  Widget.Txt_Stage:SetText(NameText .. Index + 1)
  if Widget.Btn_Stage then
    local PerformID = self.PerformList[Index + 1].ID
    self.BindIDList[#self.BindIDList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Stage.OnClicked, self, self.OnStageButtonClicked, PerformID)
    self.BindIDList[#self.BindIDList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Stage.OnHovered, self, self.OnStageButtonHovered, PerformID, Widget)
    self.BindIDList[#self.BindIDList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Stage.OnUnhovered, self, self.OnStageButtonUnhovered, PerformID, Widget)
    self.BindIDList[#self.BindIDList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Stage.OnPressed, self, self.OnStageButtonPressed, PerformID, Widget)
    self.BindIDList[#self.BindIDList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Stage.OnReleased, self, self.OnStageButtonReleased, PerformID, Widget)
  end
end

function c_UMG_StoryDetails:OnStageButtonClicked(DelegateID, PerformID)
  if nil == PerformID then
    return
  end
  _SP.Logger.LogFormat("c_UMG_StoryDetails:OnStageButtonClicked - \231\130\185\229\135\187\232\136\158\229\143\176\230\140\137\233\146\174\239\188\140\229\137\167\230\131\133ID: %d", PerformID)
  self.ParentSubModule.Delegate_EnterDramaState:Broadcast(PerformID)
end

function c_UMG_StoryDetails:OnStageButtonHovered(DelegateID, PerformID, Widget)
  Widget:PlayAnimation(Widget.Hover)
end

function c_UMG_StoryDetails:OnStageButtonUnhovered(DelegateID, PerformID, Widget)
  Widget:PlayAnimationReverse(Widget.Hover)
end

function c_UMG_StoryDetails:OnStageButtonPressed(DelegateID, PerformID, Widget)
  Widget:PlayAnimation(Widget.Click)
end

function c_UMG_StoryDetails:OnStageButtonReleased(DelegateID, PerformID, Widget)
  Widget:PlayAnimationReverse(Widget.Click)
end

function c_UMG_StoryDetails:OnHidden()
  self:ClearBind()
  self:UpdateGamepadTip(false)
end

function c_UMG_StoryDetails:ClearBind()
  for _, BindID in pairs(self.BindIDList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
  end
  self.BindIDList = {}
end

function c_UMG_StoryDetails:ShowStaticText()
  self:SetWidgetLuaBindingLocalizedText("StaticText_10", 1101200016)
end

function c_UMG_StoryDetails:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    local UMG_ClueBoardMain = self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardMain")
    if UMG_ClueBoardMain then
      UMG_ClueBoardMain:CloseSidebar()
    end
  end
  return true
end

function c_UMG_StoryDetails:UpdateGamepadTip(bOpen)
  local UMG_ClueBoardMain = self.ViewModel:GetWidgetLuaObject("UMG_ClueBoardMain")
  if not UMG_ClueBoardMain or not UMG_ClueBoardMain.OperationController then
    return
  end
  local OperationListGamepad = {}
  if bOpen then
    if #self.PerformList > 0 then
      OperationListGamepad = {
        {DescID = 1101200021},
        {DescID = 1010700007},
        {DescID = 1000012122}
      }
    else
      OperationListGamepad = {
        {DescID = 1000012122}
      }
    end
    UMG_ClueBoardMain.OperationController:SetOperationOnGamepad(OperationListGamepad)
  else
    UMG_ClueBoardMain:InitGamepadTip()
  end
end

return c_UMG_StoryDetails
