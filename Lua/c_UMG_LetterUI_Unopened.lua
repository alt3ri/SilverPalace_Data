local c_UMG_LetterUI_Unopened = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

local function GetRichTextTransData(LanguageID)
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(LanguageID)
  return _SP.RichTextUtil.TryRichTextConversation(Text)
end

function c_UMG_LetterUI_Unopened:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.LetterUISystem = self:GetSubModuleSystem("LetterUI")
  self.UnopenedIds = {}
  self.ItemClickHandleMap = {}
  self.ItemClickedOwner = nil
  self.ItemClickedCallback = nil
  self.bVisible = false
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text", 1980500004)
end

function c_UMG_LetterUI_Unopened:OnUnInitialize()
  self:HideList()
  self:SetItemClickedCallback(nil, nil)
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_LetterUI_Unopened:OnShow()
  self:SetVisibility(self.bVisible == true)
end

function c_UMG_LetterUI_Unopened:OnHidden()
  self:HideList()
end

function c_UMG_LetterUI_Unopened:SetItemClickedCallback(Owner, Callback)
  self.ItemClickedOwner = Owner
  self.ItemClickedCallback = Callback
end

function c_UMG_LetterUI_Unopened:SetVisibility(Visibility)
  self.bVisible = true == Visibility
  local Vis = self.bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBP:SetVisibility(Vis)
end

function c_UMG_LetterUI_Unopened:RefreshData()
  self.UnopenedIds = self.LetterUISystem:BuildUnopenedListData()
  return #self.UnopenedIds
end

function c_UMG_LetterUI_Unopened:RefreshList()
  local DataLen = self:RefreshData()
  self:ClearItemClickHandles()
  if 0 == DataLen then
    self.WidgetBinding.SW_State_ActiveWidgetIndex = 1
    self.WidgetBP.UniFallView:ClearItems()
    return 0
  end
  self.WidgetBinding.SW_State_ActiveWidgetIndex = 0
  self.WidgetBP.UniFallView:BP_ResetItems(DataLen)
  return DataLen
end

function c_UMG_LetterUI_Unopened:HideList()
  self:ClearItemClickHandles()
end

function c_UMG_LetterUI_Unopened:GetNextLetterId(CurrentLetterId)
  local UnopenedIds = self.UnopenedIds
  if not UnopenedIds or 0 == #UnopenedIds then
    return nil
  end
  if CurrentLetterId then
    for Index, LetterId in ipairs(UnopenedIds) do
      if LetterId == CurrentLetterId then
        return UnopenedIds[Index + 1] or UnopenedIds[1]
      end
    end
  end
  return UnopenedIds[1]
end

function c_UMG_LetterUI_Unopened:ClearItemClickHandles()
  for ItemIndex, Handle in pairs(self.ItemClickHandleMap or {}) do
    if Handle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
    self.ItemClickHandleMap[ItemIndex] = nil
  end
end

function c_UMG_LetterUI_Unopened:OnSenderIconLoaded(Texture, ImgWidget)
  if Texture then
    ImgWidget:SetBrushFromTexture(Texture, false)
  end
end

function c_UMG_LetterUI_Unopened:BindEvent_UniFallView_BP_OnEntryInitialized(Index, Widget)
  if not Index then
    return
  end
  local ItemIndex = Index + 1
  local LetterId = self.UnopenedIds[ItemIndex]
  if not LetterId then
    return
  end
  local UIInfo = self.LetterUISystem.LetterModule:GetLetterUIInfoByLetterId(LetterId)
  if UIInfo then
    Widget.Tex_Describe:SetText(GetRichTextTransData(UIInfo.Title))
    local SenderNameId = UIInfo.SenderName
    local SenderName = ""
    if SenderNameId and "" ~= SenderNameId and 0 ~= tonumber(SenderNameId) then
      SenderName = GetRichTextTransData(SenderNameId)
    end
    Widget.UMG_LetterUI_Head_Item.Tex_Name:SetText(SenderName)
    if UIInfo.SenderIcon and "" ~= UIInfo.SenderIcon then
      self.IconLoader:LoadIcon(UIInfo.SenderIcon, self, self.OnSenderIconLoaded, Widget.UMG_LetterUI_Head_Item.Img_Photo_Bg_3)
    end
  end
  local OldHandle = self.ItemClickHandleMap[ItemIndex]
  if OldHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(OldHandle)
  end
  local Handle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnItemClicked, LetterId)
  self.ItemClickHandleMap[ItemIndex] = Handle
end

function c_UMG_LetterUI_Unopened:BindEvent_UniFallView_BP_OnEntryReleased(Index, Widget)
  if not Index then
    return
  end
  local ItemIndex = Index + 1
  local Handle = self.ItemClickHandleMap[ItemIndex]
  if Handle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.ItemClickHandleMap[ItemIndex] = nil
end

function c_UMG_LetterUI_Unopened:OnItemClicked(_DelegateID, LetterId)
  if self.ItemClickedOwner and self.ItemClickedCallback then
    self.ItemClickedCallback(self.ItemClickedOwner, LetterId, true)
  end
end

return c_UMG_LetterUI_Unopened
