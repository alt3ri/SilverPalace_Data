local c_UMG_Mail_Main_Panel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Mail_Main_Panel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Receive_New_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Delete_Mail_New_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_Mail_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Txt_Describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Sender_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Sender_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Mail_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Sender_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.RedDotWidgetRegisterIDTable = {}
  self.BindLinkListClick = {}
end

function c_UMG_Mail_Main_Panel:OnUnInitialize()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self.MailUISystem.Delegate_UpdateMailList:UnBind()
  self.MailUISystem.Delegate_DeleteMail:UnBind()
  self.MailUISystem.Delegate_AddMail:UnBind()
  self.MailUISystem.Delegate_ReceiveAttachment:UnBind()
  self.MailUISystem.Delegate_ReceiveFail:UnBind()
  self.MailUISystem.Delegate_ReadMail:UnBind()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Mail_Main_Panel:OnShow()
  self.MailUISystem = self.ParentSubModule.SubSystems.MailUI
  self.MailButtonBind = {}
  self.ItemClickHandle = {}
  self.ItemHoverHandle = {}
  self.MailData = {}
  self.ItemImgTable = {}
  self.MailTimeTable = {}
  self.MailCount = 0
  self.SelectMailIndex = 1
  self.bNeedCheck = false
  self.CheckNoRoom = false
  self.ReadMailNum = 0
  self.MailUISystem.Delegate_UpdateMailList:Bind(self, self.UpdateMailList)
  self.MailUISystem.Delegate_DeleteMail:Bind(self, self.RealTimeDelUpdata)
  self.MailUISystem.Delegate_AddMail:Bind(self, self.RealTimeAddUpdata)
  self.MailUISystem.Delegate_ReceiveAttachment:Bind(self, self.OnReceiveAllAttachment)
  self.MailUISystem.Delegate_ReceiveFail:Bind(self, self.ReceiveAttachmentFail)
  self.MailUISystem.Delegate_ReadMail:Bind(self, self.OnReadMail)
  self.RefreshTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.RefreshTimer:Bind(self, self.RefreshRemainTime)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.CurTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds() or os.time()
  self.UniFallViewMailListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Mail_New.BP_OnEntryInitialized, self, self.OnMailListEntryInitialized)
  self.MailListFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Mail_New.BP_OnListInitFinished, self, self.OnMailListEntryInitFinished)
  self.UniFallViewMailReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Mail_New.BP_OnEntryReleased, self, self.OnMailListEntryReleased)
  self.UniFallViewAttachmentFinishedScrollingHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Mail_New.BP_OnFinishedScrolling, self, self.OnFinishedScrolling)
  self.WidgetBP.List_Mail_Attachment_Common:SetScrollbarVisibility(UE.ESlateVisibility.Collapsed)
  self.UniFallViewQuestionListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Mail_Questionnaire.BP_OnEntryInitialized, self, self.OnQuestionListEntryInitialized)
  self.UniFallViewQuestionReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Mail_Questionnaire.BP_OnEntryReleased, self, self.OnQuestionListEntryReleased)
  if self.WebBrowserCloseHandle == nil then
    self.WebBrowserCloseHandle = _SP.DelegateEntry:RegisterCPPDelegate_String(self.WidgetBP.Txt_Title.OnInnerBrowserClosed, self, self.OnInnerBrowserClosed)
  end
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("Txt_Sender_1_Text", 1010400007)
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("Text_GamepadGoTip", 1010400038)
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("Text_NoItemTips", 1010400039)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_NoItemTips_Text", 1010400039)
  self.WidgetBP.Btn_Delete_New.Text_Info:SetText((_SP.MultiLanguageManager:GetLanguageTransData(1010400004)))
  self.WidgetBP.Btn_Delete_New.Key_Console:WBPSetText((_SP.MultiLanguageManager:GetLanguageTransData(1000001003)))
  self.WidgetBP.Btn_All_Receive_New.Text_Info:SetText((_SP.MultiLanguageManager:GetLanguageTransData(1010400005)))
  self.WidgetBP.Btn_All_Receive_New.Key_Console:WBPSetText((_SP.MultiLanguageManager:GetLanguageTransData(1000001004)))
  self.WidgetBP.Btn_Receive_New.Text_Info:SetText((_SP.MultiLanguageManager:GetLanguageTransData(1010400003)))
  self.WidgetBP.Btn_Receive_New.Key_Console:WBPSetText((_SP.MultiLanguageManager:GetLanguageTransData(1000001001)))
  self.WidgetBP.Btn_Delete_Mail_New.Text_Info:SetText((_SP.MultiLanguageManager:GetLanguageTransData(1010400002)))
  self.WidgetBP.Btn_Delete_Mail_New.Key_Console:WBPSetText((_SP.MultiLanguageManager:GetLanguageTransData(1000001001)))
  self.WidgetBP.InputPrompt_LS.Txt_Key:SetText((_SP.MultiLanguageManager:GetLanguageTransData(1000001025)))
  self:UpdateMailList()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:TrackDataReportByShow()
  local IsNoRcvAttachmentMailCount = self.MailUISystem:GetIsNoRcvAttachmentMail()
  self:OnUpdateNoRcvAttachmentMailCount(IsNoRcvAttachmentMailCount)
end

function c_UMG_Mail_Main_Panel:OnHidden()
  self.IsQuestionnaireOpen = false
  _SP.UIManager:ClearFullExclusive()
  self:TrackDataReportByHide()
  self:ClearData()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if self.RefreshTimer then
    self.RefreshTimer:UnBind()
    self.RefreshTimer = nil
  end
end

function c_UMG_Mail_Main_Panel:OnCoreTick(DeltaTime)
  if self.RefreshTimer and self.RefreshTimer:IsStart() then
    self.RefreshTimer:TickEvent(DeltaTime)
  end
  if self.IsQuestionnaireOpen then
    self.QuestionnaireHitCheckTime = (self.QuestionnaireHitCheckTime or 0) + DeltaTime
    if self.QuestionnaireHitCheckTime >= 0.5 then
      self.QuestionnaireHitCheckTime = 0
      self:CheckQuestionnaireHitPath()
    end
  end
end

function c_UMG_Mail_Main_Panel:CheckQuestionnaireHitPath()
  local MailMain = self.ViewModel:GetWidgetBlueprintObject("UMG_Mail_Main")
  local Top = MailMain and MailMain.UMG_Common_Top
  local TopInfo = Top and Top.UMG_Common_TopInfo_Group
  local RuleCell = TopInfo and TopInfo.UMG_Common_Rule_Cell
  local RuleButton = RuleCell and RuleCell.WBP_Common_Btn_Information
  local ClickArea = RuleButton and RuleButton.Btn_ClickArea
  if not ClickArea or not UE.UKismetSystemLibrary.IsValid(ClickArea) then
    return
  end
  local GameUIManager = _SP.UIManager.UIManager
  local HitPathCache = GameUIManager and GameUIManager.WidgetCenterHitPathQueryCache
  if HitPathCache then
    HitPathCache:Remove(ClickArea)
  end
  if not _SP.UIManager:IsWidgetCenterInHitPath(ClickArea) then
    if not self.bQuestionnaireBlockedRuleButton then
      self.bQuestionnaireBlockedRuleButton = true
      _SP.Logger.Log("[MailQuestionnaire] Rule button not in hit path")
    end
  elseif self.bQuestionnaireBlockedRuleButton then
    self:ClearQuestionnaireInput("rule-button-restored")
  end
end

function c_UMG_Mail_Main_Panel:ClearQuestionnaireInput(Reason)
  if not self.IsQuestionnaireOpen then
    return
  end
  self.IsQuestionnaireOpen = false
  local GameUIManager = _SP.UIManager.UIManager
  local InputManager = GameUIManager and GameUIManager.SPUIInputManager
  local ExclusiveOwner = InputManager and InputManager:GetFullExclusiveControllerID()
  local bOwnsExclusive = nil ~= ExclusiveOwner and ExclusiveOwner == self.ControllerID
  if bOwnsExclusive then
    _SP.UIManager:ClearFullExclusive()
  end
  _SP.Logger.LogFormat("[MailQuestionnaire] Input cleanup: reason=%s controller=%s exclusiveOwner=%s cleared=%s", Reason, tostring(self.ControllerID), tostring(ExclusiveOwner), tostring(bOwnsExclusive))
end

function c_UMG_Mail_Main_Panel:OnInnerBrowserClosed(DelID, URL)
  local mailinfo = self.MailData[self.SelectMailIndex]
  if mailinfo then
    self.MailUISystem.MailSystem:CSReqQuestionnaireData(mailinfo.QuestionnaireID)
  end
end

function c_UMG_Mail_Main_Panel:OnRecvQuery(MailID, SurveyID, IsComplete)
  for i = 1, #self.MailData do
    if self.MailData[i].mail_id == MailID then
      local QuestionnaireDatas = self.MailData[i].questionnaires
      if QuestionnaireDatas then
        for QuestionnaireIndex = 1, #QuestionnaireDatas do
          if QuestionnaireDatas[QuestionnaireIndex].survey_id == SurveyID then
            QuestionnaireDatas[QuestionnaireIndex].completed = IsComplete
            break
          end
        end
      end
    end
  end
  if self.MailData[self.SelectMailIndex].mail_id == MailID and IsComplete then
    local ItemsCount = self.WidgetBP.List_Mail_Questionnaire:GetListItems()
    if ItemsCount > 0 then
      local Widget = self.WidgetBP.List_Mail_Questionnaire:GetEntryWidgetFromItem(0)
      if Widget then
        local GoContent = _SP.MultiLanguageManager:GetLanguageTransData(1010400054)
        Widget.Txt_Go:SetText(GoContent)
        local GamePadGoContent = _SP.MultiLanguageManager:GetLanguageTransData(1000001009)
        Widget.Txt_GamepadGoTip:SetText(GoContent)
      end
    end
  end
end

function c_UMG_Mail_Main_Panel:BindEvent_Btn_Delete_New_ButtonClickedEvent()
  local MailCount = self.MailUISystem:GetMailCount()
  if MailCount <= 0 then
    return
  end
  local popUpSubModule = self:GetOtherSubModule("Popup")
  if not popUpSubModule then
    _SP.Logger.LogFormat("c_UMG_Mail_Main_Panel:BindEvent_Btn_Receive_New_ButtonClickedEvent popUpSubModule is nil")
    return
  end
  local popSystem = popUpSubModule:GetSubModuleSystem("PopupSystem")
  if not popSystem then
    _SP.Logger.LogFormat("c_UMG_Mail_Main_Panel:BindEvent_Btn_Receive_New_ButtonClickedEvent popSystem is nil")
    return
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1019900004)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010400014)
  
  function args.confirmCallBack()
    self.MailUISystem:ReqDeleteAllReadedMail()
    self.WidgetBP.List_Mail_New:BP_SetSelectedItem(self.SelectMailIndex - 1)
  end
  
  args.cancelCallBack = self.OnCancelDelete
  args.luaObject = self
  popSystem:OnOpenDialog(args)
end

function c_UMG_Mail_Main_Panel:OnCancelDelete()
end

function c_UMG_Mail_Main_Panel:BindEvent_Btn_All_Receive_New_ButtonClickedEvent()
  local MailCount = self.MailUISystem:GetMailCount()
  if MailCount <= 0 then
    return
  end
  local IsNoRcv = self.MailUISystem:GetIsNoRcvAttachmentMail()
  if not IsNoRcv then
    return
  end
  self.MailUISystem:ReqGetAllMailAttachments()
end

function c_UMG_Mail_Main_Panel:BindEvent_Btn_Receive_New_ButtonClickedEvent()
  local curMailInfo = self.MailData[self.SelectMailIndex]
  if not curMailInfo then
    return
  end
  local mailID = curMailInfo.mail_id
  local PopUp = self:GetOtherSubModule("Popup")
  if self:CheckIfMailOutOfDate(curMailInfo) and PopUp then
    PopUp:ShowToastWidgetByID(1010400031)
    return
  end
  self.MailUISystem:ReqGetMailAttachments(mailID)
end

function c_UMG_Mail_Main_Panel:BindEvent_Btn_Delete_Mail_New_ButtonClickedEvent()
  local curMailInfo = self.MailData[self.SelectMailIndex]
  if not curMailInfo then
    return
  end
  local mailID = curMailInfo.mail_id
  local popUpSubModule = self:GetOtherSubModule("Popup")
  if not popUpSubModule then
    _SP.Logger.LogFormat("c_UMG_Mail_Main_Panel:BindEvent_Btn_Receive_New_ButtonClickedEvent popUpSubModule is nil")
    return
  end
  local popSystem = popUpSubModule:GetSubModuleSystem("PopupSystem")
  if not popSystem then
    _SP.Logger.LogFormat("c_UMG_Mail_Main_Panel:BindEvent_Btn_Receive_New_ButtonClickedEvent popSystem is nil")
    return
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1019900004)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010400016)
  
  function args.confirmCallBack()
    self.MailUISystem:ReqDeleteMail(mailID)
    self.WidgetBP.List_Mail_New:BP_SetSelectedItem(0)
  end
  
  args.cancelCallBack = self.OnCancelDelete
  args.luaObject = self
  popSystem:OnOpenDialog(args)
end

function c_UMG_Mail_Main_Panel:OnMailListEntryInitialized(DelegateID, Index, Widget)
  local mailIndex = Index + 1
  local mailInfo = self.MailData[mailIndex]
  if not mailInfo or mailInfo.bDelete then
    return
  end
  self:BindMailButtonEvent(mailIndex)
  self:SetMailItem(mailIndex)
  self:SetMailInfo(mailIndex)
  local RedDotModule = self:GetOtherSubModule("RedDotUI")
  if RedDotModule then
    self.RedDotWidgetRegisterIDTable[mailIndex] = RedDotModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Mail_Item, Widget.UMG_Common_RedDot, mailInfo.mail_id)
  end
  self:TrackDataReportByExposure(mailIndex)
  if mailIndex + 10 > #self.MailUISystem:GetCacheMailList() and not self.MailUISystem:IsGetAllMail() and not self.MailUISystem:IsMailDataAppend() then
    self.MailUISystem:ReqMailData(20)
  end
end

function c_UMG_Mail_Main_Panel:OnMailListEntryInitFinished()
  if not self.CheckNoRoom then
    self:OnMailClicked(self.SelectMailIndex, false)
    self:UpdateMailDetails(self.SelectMailIndex)
  end
  if self.bShowToast then
    self:ShowToast(not self.WidgetBP.List_Mail_New:IsScrollToTop())
    self.bShowToast = false
  end
  if self.RefreshTimer and not self.RefreshTimer:IsStart() then
    self.RefreshTimer:Start(true, 1)
  end
end

function c_UMG_Mail_Main_Panel:BindEvent_List_Mail_Attachment_Common_BP_OnListInitFinished()
  if self.CheckNoRoom then
    self:ReceiveAttachmentFail()
    self.CheckNoRoom = false
  end
end

function c_UMG_Mail_Main_Panel:OnQuestionListEntryInitialized(DelegateID, Index, Widget)
  if not (self.MailData and self.SelectMailIndex) or self.SelectMailIndex < 0 or self.SelectMailIndex > #self.MailData then
    return
  end
  local LinkIndex = Index + 1
  local QuestionLinkData, NormalLinkData
  local IsQuestionnaires = false
  local MailData = self.MailData[self.SelectMailIndex]
  if not MailData.URLDatas then
    IsQuestionnaires = true
    QuestionLinkData = MailData.questionnaires
  end
  if not MailData.questionnaires then
    IsQuestionnaires = false
    NormalLinkData = MailData.URLDatas
  end
  if MailData.questionnaires and MailData.URLDatas then
    if LinkIndex <= #MailData.questionnaires then
      local QuestionnairesData = MailData.questionnaires[LinkIndex]
      if QuestionnairesData.completed then
        local GoContent = _SP.MultiLanguageManager:GetLanguageTransData(1010400054)
        Widget.Txt_Go:SetText(GoContent)
      else
        local GoContent = _SP.MultiLanguageManager:GetLanguageTransData(1010400006)
        Widget.Txt_Go:SetText(GoContent)
      end
      IsQuestionnaires = true
      QuestionLinkData = MailData.questionnaires
    else
      LinkIndex = LinkIndex - #MailData.questionnaires
      NormalLinkData = MailData.URLDatas[LinkIndex]
      IsQuestionnaires = false
    end
  end
  if not QuestionLinkData and not NormalLinkData then
    return
  end
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    Widget.Txt_GamepadGoTip:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Txt_GamepadGoTip:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  Widget.Txt_Go:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010400006))
  Widget.Txt_GamepadGoTip:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001009))
  _SP.Logger:Log("[c_UMG_Mail_Main_Panel] OnQuestionListEntryInitialized")
  self.BindLinkListClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Mail_Go.OnClicked, self, self.Button_MailGo_OnClicked, IsQuestionnaires, LinkIndex)
end

function c_UMG_Mail_Main_Panel:OnQuestionListEntryReleased(DelegateID, Index, Widget)
  local LinkHandle = self.BindLinkListClick[Index]
  _SP.DelegateEntry:UnRegisterCppDelegate(LinkHandle)
end

function c_UMG_Mail_Main_Panel:Button_MailGo_OnClicked(delegateID, IsQuestionnaires, LinkIndex)
  local curMailInfo = self.MailData[self.SelectMailIndex]
  if not curMailInfo then
    return
  end
  if IsQuestionnaires then
    local QuestionLinkData = curMailInfo.questionnaires[LinkIndex]
    local env = _SP.NetWork:GetServerEnv()
    if "" == env then
      env = "Dev"
      local Region = _SP.VersionUpdateManager.RegionUtil:GetUserRegion()
      local PackageType = tostring(_SP.CPPUtil.GetPackageType())
      local RegionTable = {
        CN = "CN",
        JP = "JP",
        KO = "JP",
        SG = "ASIA",
        EU = "EU",
        US = "NA"
      }
      if "Beta" == PackageType or "Release" == PackageType then
        env = PackageType .. (RegionTable[Region] or "")
      end
    end
    local roleid = ""
    if _SP.NetWork.PlayerInfo ~= nil then
      roleid = tostring(_SP.NetWork.PlayerInfo.role_id)
    end
    local worldid = tostring(_SP.NetWork:GetServerID())
    local userid = worldid .. "_" .. roleid
    local SECRET = "silver-wj-2026"
    local encEnv = UE.USPUIFunctionLibrary.EncryptEnv(env, SECRET)
    local encUserId = UE.USPUIFunctionLibrary.EncryptUserId(userid, SECRET)
    local urlhead = QuestionLinkData.url
    local urlend = string.format("?env=%s&userid=%s", encEnv, encUserId)
    local weburl = urlhead .. urlend
    curMailInfo.EncodeQuestionnaireURL = weburl
    self.IsQuestionnaireOpen = true
    self.QuestionnaireHitCheckTime = 0
    self.bQuestionnaireBlockedRuleButton = false
    _SP.Logger.Log("[MailQuestionnaire] SDK open requested")
    _SP.HESDKExt:ShowWebPageByHeSDK({
      Url = weburl,
      Orientation = UE.EWebOrientationType.landscape
    }, function(state, message)
      if 0 == state or -1 == state then
        self:ClearQuestionnaireInput(0 == state and "sdk-closed" or "sdk-open-failed")
      end
    end)
  else
    local NormalLinkData = curMailInfo.URLDatas[LinkIndex]
    UE.USPUIFunctionLibrary.LaunchURLByHeSDK(NormalLinkData.url)
  end
  self.ClickData = {}
  self.ClickData.IsQuestionnaires = IsQuestionnaires
  if IsQuestionnaires then
    self.ClickData.link_id = curMailInfo.questionnaires[LinkIndex].survey_id
    self.ClickData.link_url = curMailInfo.questionnaires[LinkIndex].url
    self.ClickData.completed = curMailInfo.questionnaires[LinkIndex].completed
  else
    self.ClickData.link_id = curMailInfo.URLDatas[LinkIndex].id
    self.ClickData.link_url = curMailInfo.URLDatas[LinkIndex].url
  end
  self:TrackDataReport(false, true)
end

function c_UMG_Mail_Main_Panel:OnMailListEntryReleased(DelegateID, i, widget)
  i = i + 1
  if self.MailButtonBind[i] then
    self:ClearButtonBind(i)
  end
  local RedDotModule = self:GetOtherSubModule("RedDotUI")
  if RedDotModule and self.RedDotWidgetRegisterIDTable[i] then
    RedDotModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotWidgetRegisterIDTable[i])
    self.RedDotWidgetRegisterIDTable[i] = nil
  end
end

function c_UMG_Mail_Main_Panel:BindEvent_List_Mail_Attachment_Common_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  local IndexN = Index + 1
  local CurMailInfo = self.MailData[self.SelectMailIndex]
  if not CurMailInfo then
    return
  end
  local AttachmentInfo = CurMailInfo.items[IndexN]
  if not AttachmentInfo then
    return
  end
  local ItemId = AttachmentInfo.item_id
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  local ItemUIConfig
  if ItemTableReader and ItemTableReader.GetItemUIConfig then
    ItemUIConfig = ItemTableReader:GetItemUIConfig(ItemId)
  end
  local ItemTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ItemId)
  local ItemInfo = ItemUIConfig or ItemTable
  if ItemInfo then
    local ItemController = self.ViewModel:GetWidgetLuaObjectByID(EntryWidgetControllerID)
    if ItemController then
      ItemController:InitView()
      local CountText
      local ItemCount = AttachmentInfo.count
      if not CurMailInfo.has_rcv_attach and CurMailInfo.NoEnoughRoom then
        CountText = "<CommonItemMiniWarn>" .. ItemCount .. "</>"
      else
        CountText = ItemCount
      end
      ItemController:SetItemID(ItemId, CountText)
      local HasReceived = CurMailInfo.has_rcv_attach
      ItemController:SetTag_Slot_State(HasReceived and "Received" or "None")
    end
    if self.ItemClickHandle[IndexN] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickHandle[IndexN])
    end
    if self.ItemHoverHandle[IndexN] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemHoverHandle[IndexN])
    end
    self.ItemClickHandle[IndexN] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnItemClicked, IndexN)
    self.ItemHoverHandle[IndexN] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, function()
      self:OnAttachmentItemHovered(IndexN)
    end)
  end
end

function c_UMG_Mail_Main_Panel:BindEvent_List_Mail_Attachment_Common_BP_OnEntryReleased(Index, Widget, EntryWidgetControllerID)
  local IndexN = Index + 1
  if self.ItemClickHandle[IndexN] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickHandle[IndexN])
    self.ItemClickHandle[IndexN] = nil
  end
  if self.ItemHoverHandle[IndexN] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemHoverHandle[IndexN])
    self.ItemHoverHandle[IndexN] = nil
  end
end

function c_UMG_Mail_Main_Panel:OnMailIconLoad(Object, Widget)
  if Object and Widget then
    Widget.Mail_Reward.ItemContent.Img_Item:SetBrushFromTexture(Object)
  end
end

function c_UMG_Mail_Main_Panel:OnMailBgIconLoad(Object, Widget)
  if Object and Widget then
    Widget.Mail_Reward.ItemContent.Img_Bg_Quality:SetBrushFromTexture(Object)
  end
end

function c_UMG_Mail_Main_Panel:OnLoadIcon(Texture, Index, List, IconName)
  if not Texture then
    return
  end
  local Widget = List:GetEntryWidgetFromItem(Index)
  if not Widget then
    return
  end
  Widget.Mail_Reward.ItemContent[IconName]:SetBrushFromTexture(Texture)
end

function c_UMG_Mail_Main_Panel:OnMailClicked(mailIndex, bPlayAnim, bFromClick)
  local oldMailIndex = self.SelectMailIndex
  if self.SelectMailIndex and self.SelectMailIndex > 0 and self.SelectMailIndex ~= mailIndex then
    local preSelectMailWidget = self.WidgetBP.List_Mail_New:GetEntryWidgetFromItem(self.SelectMailIndex - 1)
    if preSelectMailWidget then
      preSelectMailWidget.Switcher_Txt_Color:SetActiveWidgetIndex(0)
      preSelectMailWidget.Switcher_Has_Attachments:SetActiveWidgetIndex(0)
      local PreMailinfo = self.MailData[oldMailIndex]
      if PreMailinfo.important then
        preSelectMailWidget.Img_Important_bg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
  end
  self.MailUISystem:SetSelectMailIdx(mailIndex)
  self.SelectMailIndex = mailIndex
  self.WidgetBP.List_Mail_New:BP_SetSelectedItem(mailIndex - 1)
  local mailinfo = self.MailData[mailIndex]
  if not mailinfo then
    return
  end
  local IsNew = false
  if not mailinfo.open then
    self.ReadMailNum = self.ReadMailNum + 1
    self.MailUISystem:ReqReadMail(mailinfo.mail_id)
    IsNew = true
  end
  local mailWidget = self.WidgetBP.List_Mail_New:GetEntryWidgetFromItem(mailIndex - 1)
  if not mailWidget then
    return
  end
  mailWidget.Switcher_Has_Attachments:SetActiveWidgetIndex(1)
  mailWidget.Img_Important_bg:SetVisibility(UE.ESlateVisibility.Collapsed)
  mailWidget.Switcher_Txt_Color:SetActiveWidgetIndex(1)
  if nil == oldMailIndex or oldMailIndex ~= mailIndex then
    self:TrackDataReport(IsNew, false)
    self.WidgetBP.SPScrollBox_Content:SetSPScrollOffset(0)
    self:UpdateMailDetails(mailIndex)
    if bPlayAnim then
      self:PlayAnimation("Switch")
    end
  end
end

function c_UMG_Mail_Main_Panel:TrackDataReport(IsNew, ClickLink)
  local mailinfo = self.MailData[self.SelectMailIndex]
  local ShopActionID = _SP.TrackSystem:UpdateActionID("Mail")
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = ShopActionID
  event_data.mail_id = tostring(mailinfo.mail_id)
  event_data.template_id = tostring(mailinfo.template_id or 0)
  if mailinfo.items and #mailinfo.items > 0 then
    event_data.has_reward = 1
  else
    event_data.has_reward = 0
  end
  if true == IsNew then
    event_data.new_dot = "1"
  else
    event_data.new_dot = "0"
  end
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  local bHasRedDot = false
  if RedDotUIModule then
    bHasRedDot = RedDotUIModule:IsRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Mail_Item, mailinfo.mail_id)
  end
  if true == bHasRedDot then
    event_data.red_dot = "1"
  else
    event_data.red_dot = "0"
  end
  event_data.link_id = ""
  event_data.link_url = ""
  event_data.link_state = 0
  event_data.link_position = 0
  if true == ClickLink and self.ClickData ~= nil then
    event_data.link_id = self.ClickData.link_id
    event_data.link_url = self.ClickData.link_url
    if true == self.ClickData.completed then
      event_data.link_state = 1
    end
    event_data.link_position = 1
  end
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Mail, config.SubCategoryType.Mail_Read_Client, event_data)
end

function c_UMG_Mail_Main_Panel:TrackDataReportByExposure(MailIndex)
  local mailinfo = self.MailData[MailIndex]
  local ShopActionID = _SP.TrackSystem:UpdateActionID("Mail")
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = ShopActionID
  event_data.mail_id = tostring(mailinfo.mail_id)
  event_data.template_id = tostring(mailinfo.template_id or 0)
  if mailinfo.open == false then
    event_data.new_dot = "1"
  else
    event_data.new_dot = "0"
  end
  local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  local bHasRedDot = false
  if RedDotUIModule then
    bHasRedDot = RedDotUIModule:IsRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Mail_Item, mailinfo.mail_id)
  end
  if true == bHasRedDot then
    event_data.red_dot = "1"
  else
    event_data.red_dot = "0"
  end
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Mail, config.SubCategoryType.Mail_Exposure, event_data)
end

function c_UMG_Mail_Main_Panel:TrackDataReportByShow()
  local ShopActionID = _SP.TrackSystem:UpdateActionID("Mail")
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = ShopActionID
  local MailCount = self.MailUISystem:GetMailCount()
  event_data.total_count = MailCount
  local UnreadCount = 0
  for i = 1, #self.MailData do
    if self.MailData[i] and self.MailData[i].open == false then
      UnreadCount = UnreadCount + 1
    end
  end
  event_data.unread_count = UnreadCount
  event_data.source = "1"
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Mail, config.SubCategoryType.Mail_Open, event_data)
end

function c_UMG_Mail_Main_Panel:TrackDataReportByHide()
  local ShopActionID = _SP.TrackSystem:UpdateActionID("Mail")
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = ShopActionID
  event_data.read_count = self.ReadMailNum
  event_data.claimed_count = self.MailUISystem.ReceiveNum
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Mail, config.SubCategoryType.Mail_Close, event_data)
end

function c_UMG_Mail_Main_Panel:OnMailHovered(mailIndex)
  local mailWidget = self.WidgetBP.List_Mail_New:GetEntryWidgetFromItem(mailIndex - 1)
  if not mailWidget then
    return
  end
  self.WidgetBP.List_Mail_Attachment_Common:BP_SetSelectedItem(0)
end

function c_UMG_Mail_Main_Panel:OnMailUnHovered(mailIndex)
  local mailWidget = self.WidgetBP.List_Mail_New:GetEntryWidgetFromItem(mailIndex - 1)
  if not mailWidget then
    return
  end
end

function c_UMG_Mail_Main_Panel:UpdateMailList()
  local oldMailCount = self.MailCount or 0
  self.MailData = self.MailUISystem:GetMailData()
  self:CheckMailCount()
  local ListCount = math.min(self.MailUISystem:GetMaxMailShowCount(), self.MailCount)
  if self.MailData and self.MailCount > 0 then
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Switcher_Mail_ActiveWidgetIndex", 0)
    if oldMailCount > 0 and oldMailCount < self.MailCount then
      self.WidgetBP.List_Mail_New:AddItems(ListCount - oldMailCount)
    elseif 0 == oldMailCount then
      self.WidgetBP.List_Mail_New:BP_SetListItems(ListCount)
    end
  end
end

function c_UMG_Mail_Main_Panel:UpdateMailDetails(mailIndex)
  local mailInfo = self.MailData[mailIndex]
  if not mailInfo then
    return
  end
  self:ClearAttachmentAssetLoadBind()
  local mailType = mailInfo.type
  local sendTime = os.date("!%Y-%m-%d %H:%M", mailInfo.time + 28800)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Txt_Sender_Time_Text", sendTime)
  local title = mailInfo.title
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Txt_Title_Text", title)
  local sender = mailInfo.from
  self:SetWidgetLuaBindingLocalizedText("Txt_Sender_Text", 1010400013, nil, sender)
  local mailDesc = mailInfo.content
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Txt_Describe_Text", mailDesc)
  local OperationListGamepad = {
    {DescID = 1011100009},
    {DescID = 1010400002},
    {DescID = 1080100011}
  }
  self.WidgetBP.List_Mail_Attachment_Common:ScrollToTop()
  if next(mailInfo.items) == nil then
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Btn_Delete_Mail_New_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Btn_Receive_New_Visibility", UE.ESlateVisibility.Collapsed)
    self.WidgetBP.List_Mail_Attachment_Common:BP_SetListItems(0)
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Visibility_OverlayAppendix", UE.ESlateVisibility.Collapsed)
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Btn_Delete_Mail_New_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Panel_Mail_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Visibility_OverlayAppendix", UE.ESlateVisibility.SelfHitTestInvisible)
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Panel_Mail_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    local AttachmentListNum = #mailInfo.items
    self.WidgetBP.List_Mail_Attachment_Common:BP_SetListItems(AttachmentListNum)
    if mailInfo.has_rcv_attach then
      self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Btn_Delete_Mail_New_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Btn_Receive_New_Visibility", UE.ESlateVisibility.Collapsed)
    else
      self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Btn_Delete_Mail_New_Visibility", UE.ESlateVisibility.Collapsed)
      self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Btn_Receive_New_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      OperationListGamepad = {
        {DescID = 1011100009},
        {DescID = 1010400003},
        {DescID = 1080100011}
      }
    end
  end
  local QuestionaireURLCount = 0
  local NormalURLCount = 0
  if mailInfo.questionnaires then
    QuestionaireURLCount = #mailInfo.questionnaires
  end
  if mailInfo.URLDatas then
    NormalURLCount = #mailInfo.URLDatas
  end
  self.WidgetBP.List_Mail_Questionnaire:BP_SetListItems(QuestionaireURLCount + NormalURLCount)
  local UMG_Mail_Main = self.ViewModel:GetWidgetLuaObject("UMG_Mail_Main")
  UMG_Mail_Main:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_Mail_Main_Panel:BindMailButtonEvent(mailIndex)
  self:ClearButtonBind(mailIndex)
  local mailWidget = self.WidgetBP.List_Mail_New:GetEntryWidgetFromItem(mailIndex - 1)
  self.MailButtonBind[mailIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(mailWidget.Btn_Mail.OnClicked, self, function()
    self:OnMailClicked(mailIndex, true, true)
  end)
  self.MailButtonBind[mailIndex].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(mailWidget.Btn_Mail.OnHovered, self, function()
    self:OnMailHovered(mailIndex)
  end)
  self.MailButtonBind[mailIndex].OnUnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(mailWidget.Btn_Mail.OnUnhovered, self, function()
    self:OnMailUnHovered(mailIndex)
  end)
end

function c_UMG_Mail_Main_Panel:SetMailItem(mailIndex)
  local mailInfo = self.MailData[mailIndex]
  if not mailInfo then
    return
  end
  local Widget = self.WidgetBP.List_Mail_New:GetEntryWidgetFromItem(mailIndex - 1)
  if not Widget then
    return
  end
  if not mailInfo.items or next(mailInfo.items) == nil then
    Widget.Mail_Reward.Switcher_Reward:SetActiveWidgetIndex(1)
    Widget.Mail_Reward.Panel_Finish:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Panel_Finish:SetVisibility(UE.ESlateVisibility.Collapsed)
    if mailInfo.open then
      Widget.Mail_Reward.WidgetSwitcher_Normal:SetActiveWidgetIndex(1)
    else
      Widget.Mail_Reward.WidgetSwitcher_Normal:SetActiveWidgetIndex(0)
    end
  else
    Widget.Mail_Reward.Switcher_Reward:SetActiveWidgetIndex(0)
    local firstItemId = mailInfo.items[1].item_id
    local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
    local ItemUIConfig
    if ItemTableReader and ItemTableReader.GetItemUIConfig then
      ItemUIConfig = ItemTableReader:GetItemUIConfig(firstItemId)
    end
    local ItemTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, firstItemId)
    local itemInfo = ItemUIConfig or ItemTable
    if itemInfo then
      local itemPath = itemInfo.Icon
      if itemPath and "" ~= itemPath then
        self.IconLoader:SyncLoadIcon(itemPath, self, self.OnMailIconLoad, Widget.Mail_Reward)
      end
      local itemRare = itemInfo.Rare
      local bgPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Mini_2K, itemRare)
      if bgPath and "" ~= bgPath then
        self.IconLoader:SyncLoadIcon(bgPath, self, self.OnMailBgIconLoad, Widget.Mail_Reward)
      end
    end
    Widget.Mail_Reward.Mail_Reward.ItemContent.Img_Bg_Text:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Mail_Reward.Mail_Reward.ItemContent.Txt_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Mail_Reward.Mail_Reward.Frame_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Mail_Reward.Panel_Finish:SetVisibility(UE.ESlateVisibility.Collapsed)
    if mailInfo.has_rcv_attach then
      Widget.Panel_Finish:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Panel_Finish:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Mail_Main_Panel:SetMailInfo(mailIndex)
  local mailInfo = self.MailData[mailIndex]
  if not mailInfo then
    return
  end
  local Widget = self.WidgetBP.List_Mail_New:GetEntryWidgetFromItem(mailIndex - 1)
  if not Widget then
    return
  end
  local title = mailInfo.title
  local sender = mailInfo.from
  Widget.Txt_Title_Normal:SetText(title)
  Widget.Txt_Sender_Normal:SetText(sender)
  Widget.Txt_Title_Select:SetText(title)
  Widget.Txt_Sender_Select:SetText(sender)
  local remainingTime, refreshTime = self:GetRemainingTime(self.CurTime, mailInfo.expire_time)
  if -1 == refreshTime then
    self.MailTimeTable[mailIndex] = -1
  else
    self.MailTimeTable[mailIndex] = self.CurTime + refreshTime
  end
  Widget.Txt_Day:SetText(remainingTime)
  Widget.Txt_Day_Select:SetText(remainingTime)
  if next(mailInfo.items) == nil and mailInfo.open or next(mailInfo.items) ~= nil and mailInfo.has_rcv_attach then
    Widget.Panel_Received_Already:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Panel_Received_Already:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if mailInfo.important then
    Widget.Panel_Important:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Img_Important_bg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Panel_Important:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if mailIndex == self.SelectMailIndex then
    Widget.Switcher_Has_Attachments:SetActiveWidgetIndex(1)
    Widget.Switcher_Txt_Color:SetActiveWidgetIndex(1)
    Widget.Img_Important_bg:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Switcher_Has_Attachments:SetActiveWidgetIndex(0)
    Widget.Switcher_Txt_Color:SetActiveWidgetIndex(0)
  end
end

function c_UMG_Mail_Main_Panel:OnReadMail(mailIndex)
  self.MailData = self.MailUISystem:GetMailData()
  local Widget = self.WidgetBP.List_Mail_New:GetEntryWidgetFromItem(mailIndex - 1)
  if not Widget then
    return
  end
  local mailInfo = self.MailData[mailIndex]
  if next(mailInfo.items) == nil then
    Widget.Mail_Reward.Switcher_Reward:SetActiveWidgetIndex(1)
    Widget.Mail_Reward.WidgetSwitcher_Normal:SetActiveWidgetIndex(1)
    Widget.Panel_Received_Already:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Mail_Main_Panel:OnReceiveAllAttachment(MailIdx, bAllReceive)
  self.MailData = self.MailUISystem:GetMailData()
  if bAllReceive then
    self.WidgetBP.List_Mail_New:ResetAllItems()
  else
    self:SetMailItem(MailIdx)
    self:SetMailInfo(MailIdx)
    if MailIdx == self.SelectMailIndex then
      self:UpdateMailDetails(self.SelectMailIndex)
    end
  end
end

function c_UMG_Mail_Main_Panel:ClearData()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewMailListHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewMailReleaseHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MailListFinishHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewAttachmentFinishedScrollingHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.WebBrowserCloseHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewQuestionListHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewQuestionReleaseHandle)
  for _, v in pairs(self.BindLinkListClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.WebBrowserCloseHandle = nil
  self:ClearRedDotRegister()
  for key, value in pairs(self.MailButtonBind) do
    self:ClearButtonBind(key)
  end
  self:ClearAttachmentAssetLoadBind()
  self.WidgetBP.List_Mail_New:ClearItems()
  self.WidgetBP.List_Mail_Attachment_Common:ClearItems()
  self.SelectMailIndex = nil
  self.HoverMailIndex = nil
  self:ClearItemCLickBind()
  self.ReadMailNum = 0
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_Mail_Main_Panel:ClearButtonBind(mailIndex)
  if self.MailButtonBind[mailIndex] and next(self.MailButtonBind[mailIndex]) ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MailButtonBind[mailIndex].OnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MailButtonBind[mailIndex].OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MailButtonBind[mailIndex].OnUnHovered)
  end
  self.MailButtonBind[mailIndex] = {}
end

function c_UMG_Mail_Main_Panel:ClearRedDotRegister()
  local RedDotModule = self:GetOtherSubModule("RedDotUI")
  if RedDotModule then
    for _, WidgetRegisterID in pairs(self.RedDotWidgetRegisterIDTable) do
      RedDotModule:UnRegisterRedDotWidgetByRegisterID(WidgetRegisterID)
    end
  end
  self.RedDotWidgetRegisterIDTable = {}
end

function c_UMG_Mail_Main_Panel:ClearAttachmentAssetLoadBind()
  for k, v in pairs(self.ItemImgTable) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  self.ItemImgTable = {}
  self:ClearItemCLickBind()
end

function c_UMG_Mail_Main_Panel:ClearItemCLickBind()
  for key, value in pairs(self.ItemClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.ItemClickHandle = {}
  for key, value in pairs(self.ItemHoverHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value)
  end
  self.ItemHoverHandle = {}
end

function c_UMG_Mail_Main_Panel:GetRemainingTime(startTime, endTime)
  local result = _SP.MultiLanguageManager:GetLanguageTransData(1010400011)
  local remainingTime = endTime - startTime
  local refreshTime = -1
  if remainingTime < 0 then
    _SP.Logger.LogFormat("c_UMG_Mail_Main_Panel:GetRemainingTime remainingTime is not valid.")
  end
  local oneDayTime = 86400
  local oneHourTime = 3600
  local oneMinTime = 60
  if remainingTime >= oneDayTime then
    result = math.floor(remainingTime / oneDayTime)
    result = string.gsub(_SP.MultiLanguageManager:GetLanguageTransData(1010400008), "{0}", tostring(result))
    refreshTime = remainingTime % oneDayTime
  elseif remainingTime >= oneHourTime then
    result = math.floor(remainingTime / oneHourTime)
    result = string.gsub(_SP.MultiLanguageManager:GetLanguageTransData(1010400009), "{0}", tostring(result))
    refreshTime = remainingTime % oneHourTime
  elseif remainingTime >= oneMinTime then
    result = math.floor(remainingTime / oneMinTime)
    refreshTime = remainingTime % oneMinTime
    result = string.gsub(_SP.MultiLanguageManager:GetLanguageTransData(1010400010), "{0}", tostring(result))
  else
    result = _SP.MultiLanguageManager:GetLanguageTransData(1010400011)
    refreshTime = -1
  end
  return result, refreshTime
end

function c_UMG_Mail_Main_Panel:CheckIfMailOutOfDate(curMailInfo)
  local curTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds() or os.time()
  local expireTime = curMailInfo.expire_time
  if curTime > expireTime then
    return true
  end
  return false
end

function c_UMG_Mail_Main_Panel:CheckMailCount()
  self.MailCount = self.MailUISystem:GetMailCount()
  if self.MailCount <= 0 then
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Switcher_Mail_ActiveWidgetIndex", 1)
    self:ClearAttachmentAssetLoadBind()
    self.WidgetBP.List_Mail_Attachment_Common:BP_SetListItems(0)
    self.SelectMailIndex = nil
    self.HoverAttachmentIndex = nil
    self.MailUISystem:SetSelectMailIdx(0)
    _SP.UIManager:ResetAllNavigation()
  end
end

function c_UMG_Mail_Main_Panel:OnItemClicked(DelegateID, Index)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Mail_Main_Panel : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local curMailInfo = self.MailData[self.SelectMailIndex]
  if not curMailInfo or not curMailInfo.items then
    return
  end
  local curMailItems = curMailInfo.items
  local a = {}
  for _, v in pairs(curMailItems) do
    a[#a + 1] = v.item_id
  end
  local args = {ItemListIds = a, CurClickIndex = Index}
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_Mail_Main_Panel:OnAttachmentItemHovered(index)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    self.HoverAttachmentIndex = index
  end
end

function c_UMG_Mail_Main_Panel:ReceiveAttachmentFail(bAllReceive)
  local listTArray = _SP.TypeConversion.toLuaTArray(self.WidgetBP.List_Mail_Attachment_Common:GetEntryIndexArray())
  local curMailInfo = self.MailData[self.SelectMailIndex]
  if not curMailInfo then
    return
  end
  for i, v in ipairs(listTArray) do
    local Widget = self.WidgetBP.List_Mail_Attachment_Common:GetEntryWidgetFromItem(v)
    local AttachmentInfo = curMailInfo.items[i]
    if Widget and Widget.Mail_Reward and Widget.Mail_Reward.ItemContent and Widget.Mail_Reward.ItemContent.Txt_Num then
      if AttachmentInfo and not curMailInfo.has_rcv_attach and curMailInfo.NoEnoughRoom then
        Widget.Mail_Reward.ItemContent.Txt_Num:SetText("<CommonItemMiniWarn>" .. AttachmentInfo.count .. "</>")
      elseif AttachmentInfo then
        Widget.Mail_Reward.ItemContent.Txt_Num:SetText(AttachmentInfo.count)
      end
    end
  end
  self.CheckNoRoom = bAllReceive
end

function c_UMG_Mail_Main_Panel:RealTimeAddUpdata(AddMailCount)
  local PreOffset = self.WidgetBP.List_Mail_New:GetScrollOffset()
  self.MailData = self.MailUISystem:GetMailData()
  self:CheckMailCount()
  if self.MailCount > 0 then
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Switcher_Mail_ActiveWidgetIndex", 0)
  end
  local ListCount = math.min(self.MailUISystem:GetMaxMailShowCount(), self.MailCount)
  self.MailTimeTable = {}
  self:ClearRedDotRegister()
  self.WidgetBP.List_Mail_New:BP_ResetItems(ListCount)
  local PreMailIdx = self.MailUISystem.SelectIndex
  if 0 ~= PreMailIdx then
    self.WidgetBP.List_Mail_New:SetScrollOffset(PreOffset + AddMailCount)
    self:OnMailClicked(PreMailIdx + AddMailCount, false)
  else
    self.SelectMailIndex = nil
    self.MailUISystem:SetSelectMailIdx(0)
    self.WidgetBP.List_Mail_New:SetScrollOffset(0)
    self:OnMailClicked(1, false)
  end
  self.bShowToast = true
end

function c_UMG_Mail_Main_Panel:RealTimeDelUpdata(bSelectOld, newSelectIdx)
  self:CheckMailCount()
  local ListCount = math.min(self.MailUISystem:GetMaxMailShowCount(), self.MailCount)
  local _NewSelectIdx = newSelectIdx
  if not _NewSelectIdx then
    local OldSelectMailID = self.MailData[self.SelectMailIndex] ~= nil and self.MailData[self.SelectMailIndex].mail_id or 0
    _NewSelectIdx = bSelectOld and self.MailUISystem:GetMailIndex(OldSelectMailID) or 1
  end
  if not _NewSelectIdx or _NewSelectIdx <= 0 then
    _NewSelectIdx = 1
  end
  _NewSelectIdx = math.floor(_NewSelectIdx)
  self.MailData = self.MailUISystem:GetMailData()
  for key, value in pairs(self.MailButtonBind) do
    self:ClearButtonBind(key)
  end
  self.MailTimeTable = {}
  self:ClearRedDotRegister()
  self.WidgetBP.List_Mail_New:BP_ResetItems(ListCount)
  self.WidgetBP.List_Mail_New:BP_ScrollItemIntoView(_NewSelectIdx - 1)
  if self.SelectMailIndex == _NewSelectIdx then
    self.SelectMailIndex = nil
    self.MailUISystem:SetSelectMailIdx(0)
  end
  if self.MailCount > 0 then
    self:OnMailClicked(_NewSelectIdx, false)
  end
end

function c_UMG_Mail_Main_Panel:OnFinishedScrolling()
  if self.bNeedCheck and self.WidgetBP.List_Mail_New:IsScrollToTop() then
    self.ViewModel:CloseWidget("UMG_Mail_Toast")
    self.bNeedCheck = false
  end
end

function c_UMG_Mail_Main_Panel:ShowToast(bShowMailToast)
  if bShowMailToast then
    self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("Text_ToastTips", 1010400035)
    self.ViewModel:OpenWidget("UMG_Mail_Toast")
    self.bNeedCheck = true
  else
    local PopUp = self:GetOtherSubModule("Popup")
    if PopUp then
      PopUp:ShowToastWidgetByID(1010400035)
    end
  end
end

function c_UMG_Mail_Main_Panel:RefreshRemainTime()
  self.CurTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds() or os.time()
  for i = #self.MailTimeTable, 1, -1 do
    if self.MailTimeTable[i] and -1 ~= self.MailTimeTable[i] and self.CurTime >= self.MailTimeTable[i] and self.MailData[i] then
      local mailInfo = self.MailData[i]
      local RemainingTime, NewRefreshTime = self:GetRemainingTime(self.CurTime, mailInfo.expire_time)
      local Widget = self.WidgetBP.List_Mail_New:GetEntryWidgetFromItem(i - 1)
      if -1 == NewRefreshTime then
        self.MailTimeTable[i] = -1
      else
        self.MailTimeTable[i] = self.CurTime + NewRefreshTime
      end
      if Widget and Widget:IsValid() then
        Widget.Txt_Day:SetText(RemainingTime)
        Widget.Txt_Day_Select:SetText(RemainingTime)
      end
    end
  end
end

function c_UMG_Mail_Main_Panel:OnInputDeviceChanged(deviceType)
  if 2 == deviceType and self.SelectMailIndex then
    _SP.UIManager:ResetCurrentNavigationView()
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_Mail_New, self.SelectMailIndex - 1)
  end
  local ItemsCount = self.WidgetBP.List_Mail_Questionnaire:GetListItems()
  for i = 1, ItemsCount do
    local Widget = self.WidgetBP.List_Mail_Questionnaire:GetEntryWidgetFromItem(i - 1)
    if Widget then
      if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
        Widget.Txt_GamepadGoTip:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Widget.Txt_GamepadGoTip:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_Mail_Main_Panel:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if self.IsQuestionnaireOpen == true then
    _SP.UIManager:SetFullExclusive(self.ControllerID, 1)
    _SP.UIManager:ForwardUIInputEventToSDK(UIInputEvent)
    return false
  end
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X then
      self:BindEvent_Btn_Delete_New_ButtonClickedEvent()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
      self:BindEvent_Btn_All_Receive_New_ButtonClickedEvent()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LS then
      self:OnItemClicked(-1, self.HoverAttachmentIndex or 1)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
      local ItemsCount = self.WidgetBP.List_Mail_Questionnaire:GetListItems()
      if ItemsCount > 0 then
        local Widget = self.WidgetBP.List_Mail_Questionnaire:GetEntryWidgetFromItem(0)
        if Widget and Widget.Btn_Mail_Go:IsVisible() then
          local curMailInfo = self.MailData[self.SelectMailIndex]
          local IsQustionnies = false
          if curMailInfo.questionnaires and #curMailInfo.questionnaires > 0 then
            IsQustionnies = true
          end
          self:Button_MailGo_OnClicked(nil, IsQustionnies, 1)
          return true
        end
      end
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look then
      if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
        _SP.UIUtil.SPScrollBoxNavigationHappened(self.WidgetBP.SPScrollBox_Content, UIInputEvent.AxisValue)
      end
      return true
    end
  end
  return false
end

function c_UMG_Mail_Main_Panel:OnUpdateNoRcvAttachmentMailCount(IsNoRecvAttachment)
  self.WidgetBP.Btn_All_Receive_New:WBPSetDisableNotHit(not IsNoRecvAttachment)
end

return c_UMG_Mail_Main_Panel
