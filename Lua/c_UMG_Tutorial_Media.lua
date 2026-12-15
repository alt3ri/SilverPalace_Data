local c_UMG_Tutorial_Media = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Tutorial_Media:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Switcher_Movie_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Button_Left_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Left_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Right_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Left_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Right_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Right_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Des_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PaginationController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.List_Point)
  if not self.PaginationController then
    _SP.Logger.LogWarn("c_UMG_Tutorial_Media:OnInitialize() PaginationController is nil")
  end
  self.BindIDMovieLoadFinish = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Movie.OnMovieLoadFinish, self, self.OnMovieLoadFinish)
  self.OnPrevPageClickedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnNextPageClickedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPageShownDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:SetWidgetLuaBindingLocalizedText("Button_Left_Key_Console_Txt_Key_Text", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("Button_Right_Key_Console_Txt_Key_Text", 1000001008)
  self.PreEntryTextID = 1860000016
  self.NextEntryTextID = 1860000017
  self.PageList = {}
  self.PageIndex = 0
  self.bHasPrevEntry = false
  self.bHasNextEntry = false
end

function c_UMG_Tutorial_Media:OnUnInitialize()
  if self.BindIDMovieLoadFinish then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindIDMovieLoadFinish)
    self.BindIDMovieLoadFinish = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.OnPrevPageClickedDelegate then
    self.OnPrevPageClickedDelegate:RemoveAll()
  end
  if self.OnNextPageClickedDelegate then
    self.OnNextPageClickedDelegate:RemoveAll()
  end
  if self.OnPageShownDelegate then
    self.OnPageShownDelegate:RemoveAll()
  end
end

function c_UMG_Tutorial_Media:OnShow()
end

function c_UMG_Tutorial_Media:OnHidden()
  self.WidgetBP.Movie:Close()
end

function c_UMG_Tutorial_Media:SetPageList(PageList, bHasPrevEntry, bHasNextEntry)
  self.PageList = PageList or {}
  self.PageIndex = 0
  self.bHasPrevEntry = bHasPrevEntry
  self.bHasNextEntry = bHasNextEntry
  if self.PaginationController then
    self.PaginationController:InitPointWidget(#self.PageList, 1)
  end
end

function c_UMG_Tutorial_Media:ShowPage(PageIndex)
  local PageData = self.PageList[PageIndex + 1]
  if not PageData then
    return
  end
  self.PageIndex = PageIndex
  self:PlayAnimation("Common_Refresh")
  local GuideIcon = PageData.GuideIcon
  local GuideVideo = PageData.GuideVideo
  if GuideIcon then
    self.WidgetBinding.Switcher_Movie_ActiveWidgetIndex = 0
    self.IconLoader:LoadIcon(GuideIcon, self, self.OnLoadIcon, self.WidgetBP.Img_tutorial)
  elseif GuideVideo then
    self.WidgetBinding.Switcher_Movie_ActiveWidgetIndex = 1
    local MovieFullPath = _SP.PathUtil.GetMoviePath(GuideVideo)
    self.WidgetBP.Movie:OpenSourceByPath(MovieFullPath, false)
  end
  _SP.UIManager.RichTextReParser:CleanCachedText(self.ViewModel.ViewModelID, self.ControllerID, "Txt_Des_Text")
  self:SetWidgetLuaBindingLocalizedText("Txt_Des_Text", PageData.GuideContent)
  self:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", PageData.GuideTitle)
  if self.PaginationController then
    self.PaginationController:SetNewIndex(PageIndex + 1)
  end
  self:UpdateEntryChangeState()
  self.OnPageShownDelegate:Broadcast(PageIndex)
end

function c_UMG_Tutorial_Media:RegisterPageShownDelegate(LuaObject, Callback, ...)
  return self.OnPageShownDelegate:Register(LuaObject, Callback, ...)
end

function c_UMG_Tutorial_Media:UnRegisterPageShownDelegate(BindID)
  self.OnPageShownDelegate:UnRegister(BindID)
end

function c_UMG_Tutorial_Media:RegisterPrevPageClickedDelegate(LuaObject, Callback, ...)
  return self.OnPrevPageClickedDelegate:Register(LuaObject, Callback, ...)
end

function c_UMG_Tutorial_Media:UnRegisterPrevPageClickedDelegate(BindID)
  self.OnPrevPageClickedDelegate:UnRegister(BindID)
end

function c_UMG_Tutorial_Media:RegisterNextPageClickedDelegate(LuaObject, Callback, ...)
  return self.OnNextPageClickedDelegate:Register(LuaObject, Callback, ...)
end

function c_UMG_Tutorial_Media:UnRegisterNextPageClickedDelegate(BindID)
  self.OnNextPageClickedDelegate:UnRegister(BindID)
end

function c_UMG_Tutorial_Media:PrevPage()
  local bEntryOverflow = false
  if self.PageIndex > 0 then
    self:ShowPage(self.PageIndex - 1)
  else
    bEntryOverflow = true
  end
  self.OnPrevPageClickedDelegate:Broadcast(self.PageIndex, bEntryOverflow)
end

function c_UMG_Tutorial_Media:NextPage()
  local bEntryOverflow = false
  if self.PageIndex + 1 < #self.PageList then
    self:ShowPage(self.PageIndex + 1)
  else
    bEntryOverflow = true
  end
  self.OnNextPageClickedDelegate:Broadcast(self.PageIndex, bEntryOverflow)
end

function c_UMG_Tutorial_Media:UpdateEntryChangeState()
  local bHasPrev = self.PageIndex > 0 or self.bHasPrevEntry
  local bHasNext = self.PageIndex + 1 < #self.PageList or self.bHasNextEntry
  if bHasPrev then
    self:SetWidgetLuaBindingValue("Txt_Left_Text", "<S_Content_24>" .. _SP.MultiLanguageManager:GetLanguageTransData(self.PreEntryTextID) .. "</>")
    self:SetWidgetLuaBindingValue("Button_Left_bDisableNotHit", false)
  else
    self:SetWidgetLuaBindingValue("Txt_Left_Text", "<S_Content_24_0.4>" .. _SP.MultiLanguageManager:GetLanguageTransData(self.PreEntryTextID) .. "</>")
    self:SetWidgetLuaBindingValue("Button_Left_bDisableNotHit", true)
  end
  if 0 == self.PageIndex then
    self:SetWidgetLuaBindingValue("Txt_Left_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Txt_Left_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if bHasNext then
    self:SetWidgetLuaBindingValue("Txt_Right_Text", "<S_Content_24>" .. _SP.MultiLanguageManager:GetLanguageTransData(self.NextEntryTextID) .. "</>")
    self:SetWidgetLuaBindingValue("Button_Right_bDisableNotHit", false)
  else
    self:SetWidgetLuaBindingValue("Txt_Right_Text", "<S_Content_24_0.4>" .. _SP.MultiLanguageManager:GetLanguageTransData(self.NextEntryTextID) .. "</>")
    self:SetWidgetLuaBindingValue("Button_Right_bDisableNotHit", true)
  end
  if self.PageIndex + 1 == #self.PageList then
    self:SetWidgetLuaBindingValue("Txt_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Txt_Right_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Tutorial_Media:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function c_UMG_Tutorial_Media:OnMovieLoadFinish()
  self.WidgetBP.Movie:SetLooping(true)
  self.WidgetBP.Movie:Play()
end

function c_UMG_Tutorial_Media:BindEvent_Button_Left_ButtonClickedEvent()
  self:PrevPage()
end

function c_UMG_Tutorial_Media:BindEvent_Button_Right_ButtonClickedEvent()
  self:NextPage()
end

return c_UMG_Tutorial_Media
