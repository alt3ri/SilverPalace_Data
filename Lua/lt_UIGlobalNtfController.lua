local lt_UIGlobalNtfController = {}

function lt_UIGlobalNtfController:OnConstruct()
  self.RegisterNetHandlersID = {}
  self.MarqueeDatas = {}
  self.AccTime = 0
  self.OnLanguageChangedHandle = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnLanguageChanged)
  if _SP.NetWork then
    self.RegisterNetHandlersID[#self.RegisterNetHandlersID + 1] = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MARQUEE_NTF.cmd, self, self.OnSCMarqueeNtf)
  end
end

function lt_UIGlobalNtfController:OnUnInitialize()
  if _SP.NetWork then
    for i = 1, #self.RegisterNetHandlersID do
      _SP.NetWork:UnRegisterNetHandler(self.RegisterNetHandlersID[i])
    end
  end
  if self.OnLanguageChangedHandle then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.OnLanguageChangedHandle)
    self.OnLanguageChangedHandle = nil
  end
end

function lt_UIGlobalNtfController:OnSCMarqueeNtf(msg)
  if msg then
    for i = 1, #msg.marquees do
      local SameMarquee = self:GetMarqueeByID(msg.marquees[i].marqueeId)
      if nil == SameMarquee then
        self.MarqueeDatas[#self.MarqueeDatas + 1] = msg.marquees[i]
      else
        SameMarquee = msg.marquees[i]
      end
      local ContentList = msg.marquees[i].contentList
      self:ShowNoticeToast(true, ContentList)
    end
  end
end

function lt_UIGlobalNtfController:OnLanguageChanged()
  self:UpdateNoticeText()
end

function lt_UIGlobalNtfController:UpdateNoticeText()
  local MainWidget = _SP.UIManager:GetMainWidget()
  if MainWidget and MainWidget.UMG_Common_Notice_Toast and MainWidget.UMG_Common_Notice_Toast.Txt_Notice then
    local Content = self:GetContentByLanguageType(self.CurContentList)
    if Content then
      MainWidget.UMG_Common_Notice_Toast.Txt_Notice:SetText(Content)
    end
  end
end

function lt_UIGlobalNtfController:ShowNoticeToast(bShow, ContentList)
  self.CurContentList = bShow and ContentList or nil
  local MainWidget = _SP.UIManager:GetMainWidget()
  if nil == MainWidget then
    _SP.Logger.LogWarn("lt_UIGlobalNtfController:ShowNoticeToast MainWidget is nil")
    return
  end
  local NoticeToastWidget = MainWidget.UMG_Common_Notice_Toast
  if nil == NoticeToastWidget then
    _SP.Logger.LogWarn("lt_UIGlobalNtfController:ShowNoticeToast UMG_Common_Notice_Toast is nil")
    return
  end
  local Anim = bShow and NoticeToastWidget.Common_In or NoticeToastWidget.Common_Out
  if nil == Anim then
    _SP.Logger.LogWarn("lt_UIGlobalNtfController:ShowNoticeToast Anim is nil")
    return
  end
  if not bShow then
    NoticeToastWidget:PlayAnimation(Anim)
    return
  end
  local Content = self:GetContentByLanguageType(ContentList)
  if nil == Content then
    _SP.Logger.LogWarn("lt_UIGlobalNtfController:ShowNoticeToast Content is nil")
    return
  end
  NoticeToastWidget.Txt_Notice:SetText(Content)
  NoticeToastWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  NoticeToastWidget:PlayAnimation(Anim)
end

function lt_UIGlobalNtfController:GetContentByLanguageType(ContentList)
  if type(ContentList) ~= "table" or #ContentList <= 0 then
    _SP.Logger.LogWarn("lt_UIGlobalNtfController:GetContentByLanguageType ContentList is nil or length <= 0")
    return nil
  end
  local textSettingVal = _SP.GameSettingSystem:GetSettingValue(_SP.DataManager.DataEnumTypeConfig.ESettingID.TextLanguage)
  _SP.MultiLanguageManager:LoadStartUpLanguageTable(textSettingVal)
  local CurLanguageType = _SP.MultiLanguageManager:GetLanguageType(textSettingVal)
  local LanguageType = _SP.MultiLanguageManager.LanguageType
  for _, ContentData in pairs(ContentList) do
    if ContentData and ContentData.languageType and ContentData.content then
      local type = LanguageType[ContentData.languageType]
      if CurLanguageType == type then
        return ContentData.content
      end
    end
  end
  return nil
end

function lt_UIGlobalNtfController:GetMarqueeByID(id)
  for i = 1, #self.MarqueeDatas do
    if self.MarqueeDatas[i].marqueeId == id then
      return self.MarqueeDatas[i]
    end
  end
end

function lt_UIGlobalNtfController:OnCoreTick(DeltaTime)
  self.AccTime = self.AccTime + DeltaTime
  if self.AccTime > 1 then
    self.AccTime = 0
    self:DeleteOutOfDateMarquees()
  end
end

function lt_UIGlobalNtfController:CheckIfMailOutOfDate(MarqueeOriginInfo)
  local curTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds() * 1000
  local endTime = MarqueeOriginInfo.endTime
  if nil ~= curTime and curTime > endTime then
    return true
  end
  return false
end

function lt_UIGlobalNtfController:DeleteOutOfDateMarquees()
  local DelMailIds = {}
  for i = #self.MarqueeDatas, 1, -1 do
    if self:CheckIfMailOutOfDate(self.MarqueeDatas[i]) then
      _SP.Logger.Log("del OutofDate marqueeId = %d", self.MarqueeDatas[i].marqueeId)
      DelMailIds[#DelMailIds + 1] = self.MarqueeDatas[i].marqueeId
      table.remove(self.MarqueeDatas, i)
      self:ShowNoticeToast(false)
    end
  end
end

return lt_UIGlobalNtfController
