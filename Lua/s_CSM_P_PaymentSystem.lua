local s_CSM_P_PaymentSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local GENERAL_FAIL_TEXT_ID = 1010700113
local ECodeSource = {
  SDK = "SDK",
  Server = "Server",
  Client = "Client"
}
local CODE_SUFFIX_FORMAT = " (-%d)"
local PAYMENT_UNKNOWN_CODE = 30000
local MISSING_TRANS_FORMAT = "TransInfo(%s) is empty, please check!!!"

local function GetTransTextOrNil(TransID)
  local text = _SP.MultiLanguageManager:GetLanguageTransData(TransID)
  if nil == text or "" == text or text == string.format(MISSING_TRANS_FORMAT, tostring(TransID)) then
    return nil
  end
  return text
end

local PayStateRules

local function GetPayStateRules()
  if nil == PayStateRules then
    local PayState = _SP.PaymentSystem.PayState
    PayStateRules = {
      [PayState.Fail] = {
        Source = ECodeSource.SDK
      },
      [PayState.Cancel] = {
        Source = ECodeSource.SDK,
        SilentWithoutCode = true
      },
      [PayState.ServerOrderFail] = {
        Source = ECodeSource.Server
      },
      [PayState.OrderInProgress] = {
        Source = ECodeSource.Client,
        TextID = 1010700284
      },
      [PayState.CreateOrderRejected] = {
        Source = ECodeSource.Client,
        TextID = 2701
      },
      [PayState.CreateOrderInterrupted] = {
        Source = ECodeSource.Client,
        TextID = 1010700112
      },
      [PayState.CreateOrderTimeout] = {
        Source = ECodeSource.Client,
        TextID = 1010700262
      },
      [PayState.CreateOrderInvalidResponse] = {
        Source = ECodeSource.Client,
        TextID = 2706
      },
      [PayState.ClientCheckFail] = {
        Source = ECodeSource.Client,
        TextID = GENERAL_FAIL_TEXT_ID
      }
    }
  end
  return PayStateRules
end

local ChannelNameTable = {
  psn = "psn",
  he = "he",
  apple = "apple",
  bilibili = "bilibili",
  googleplay = "googleplay",
  epic = "epic"
}
local GuestBindLangID = {Title = 1000100014, Content = 1010900177}
local UserCenterFailedOpenState = 0
local UserCenterFailedToastID = 1010310012
local PaySystemDisabledToastID = 1011220083

function s_CSM_P_PaymentSystem:OnConstruct()
  self._PayDoneBindID = nil
  self._PayShippedBindID = nil
  self._MaskingUIHandle = nil
  self._MaskingSwitchFinishBindID = nil
  self._MaskingFuncHandle = nil
  self._bMaskingCloseRequested = false
  self.PS5GoodsID = nil
  self._bShowUserCenter = false
  
  function self._OnUserCenterResultFunc(States, Message)
    self:_OnUserCenterResult(States, Message)
  end
  
  self.OnPayDoneDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPayShippedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnQuertProductDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:InitFiatCurrencyTable()
end

function s_CSM_P_PaymentSystem:OnInitialize()
  self._PayDoneBindID = _SP.PaymentSystem:RegisterPayDoneDelegate(self, self.OnPayDone)
  self._PayShippedBindID = _SP.PaymentSystem:RegisterPayShippedDelegate(self, self.OnPayShipped)
  self._QuertProductBindID = _SP.PaymentSystem:RegisterQuertProductDelegate(self, self.OnQuertProduct)
  self._MaskingFuncHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.CommonMaskingUI)
  if self._MaskingFuncHandle then
    self._MaskingFuncHandle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self._MaskingFuncHandle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisConnected)
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablished)
  self:QueryPayProductInfo()
  self:InitChargeIDByTypeSubID()
end

function s_CSM_P_PaymentSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_P_PaymentSystem:InitChargeIDByTypeSubID()
  self.ChargeIDByTypeSubID = {}
  local chargeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ChargeTable)
  if not chargeTable then
    return
  end
  for chargeID, chargeInfo in pairs(chargeTable) do
    if self.ChargeIDByTypeSubID[chargeInfo.Charge_Type] == nil then
      self.ChargeIDByTypeSubID[chargeInfo.Charge_Type] = {}
    end
    self.ChargeIDByTypeSubID[chargeInfo.Charge_Type][chargeInfo.Sub_ID] = chargeID
  end
end

function s_CSM_P_PaymentSystem:QueryPayProductInfo()
  _SP.PaymentSystem:QueryPayProductInfo()
  _SP.Logger.Log("s_CSM_P_PaymentSystem:QueryPayProductInfo: QueryPayProductInfo.")
end

function s_CSM_P_PaymentSystem:OnUnInitialize()
  local paymentSystem = _SP.PaymentSystem
  if paymentSystem then
    if self._PayDoneBindID then
      paymentSystem:UnRegisterPayDoneDelegate(self._PayDoneBindID)
      self._PayDoneBindID = nil
    end
    if self._PayShippedBindID then
      paymentSystem:UnRegisterPayShippedDelegate(self._PayShippedBindID)
      self._PayShippedBindID = nil
    end
    if self._QuertProductBindID then
      paymentSystem:UnRegisterQuertProductDelegate(self._QuertProductBindID)
      self._QuertProductBindID = nil
    end
  end
  _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
  self.NetHandler_NetDisConnected = nil
  _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
  self.NetHandler_NetEstablished = nil
  self:_CloseMaskingUI()
  if self._MaskingFuncHandle then
    _SP.SystemFunctionController:ReleaseSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.CommonMaskingUI)
    self._MaskingFuncHandle = nil
  end
  self.ChargeIDByTypeSubID = {}
  self.PS5GoodsID = nil
  self.PS5GoodsName = nil
end

function s_CSM_P_PaymentSystem:OnDisConnected()
  self.IsDisConnected = true
  _SP.Logger.Log("s_CSM_P_PaymentSystem:OnDisConnected: IsDisConnected = true.")
end

function s_CSM_P_PaymentSystem:OnEstablished()
  if self.IsDisConnected then
    _SP.Logger.Log("s_CSM_P_PaymentSystem:OnEstablished")
    self.IsDisConnected = false
    self:QueryPayProductInfo()
  end
end

function s_CSM_P_PaymentSystem:_ResolveGoodsName(goodsID)
  local chargeRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ChargeTable, goodsID)
  if not chargeRow then
    _SP.Logger.LogError("[payment] s_CSM_P_PaymentSystem:_ResolveGoodsName no GoodsName in P_ChargeTable, goodsID: %s", tostring(goodsID))
    return ""
  end
  local goodsName = chargeRow.GoodsName and GetTransTextOrNil(chargeRow.GoodsName)
  if nil == goodsName then
    _SP.Logger.LogError("[payment] s_CSM_P_PaymentSystem:_ResolveGoodsName no lang text for GoodsName[%s], goodsID: %s", tostring(chargeRow.GoodsName), tostring(goodsID))
    return ""
  end
  return goodsName
end

function s_CSM_P_PaymentSystem:IsAuditServer()
  local versionMgr = _SP.VersionUpdateManager
  local authentic = versionMgr and versionMgr.Authentic
  return nil ~= authentic and authentic:IsInAudit() == true
end

function s_CSM_P_PaymentSystem:IsGuestAccount()
  local versionMgr = _SP.VersionUpdateManager
  local authentic = versionMgr and versionMgr.Authentic
  return nil ~= authentic and authentic:IsGuestLogin() == true
end

function s_CSM_P_PaymentSystem:_CheckGuestBindBeforePay()
  if not self:IsAuditServer() or not self:IsGuestAccount() then
    return true
  end
  _SP.Logger.Log("s_CSM_P_PaymentSystem:_CheckGuestBindBeforePay audit server guest account, need bind")
  self:_ShowGuestBindPopup()
  return false
end

function s_CSM_P_PaymentSystem:_ShowGuestBindPopup()
  local PopupModule = self:GetOtherSubModule("Popup")
  if not PopupModule then
    _SP.Logger.LogError("s_CSM_P_PaymentSystem:_ShowGuestBindPopup PopupModule is nil")
    return
  end
  PopupModule:OnOpenDialog({
    title = _SP.MultiLanguageManager:GetLanguageTransData(GuestBindLangID.Title),
    content = _SP.MultiLanguageManager:GetLanguageTransData(GuestBindLangID.Content),
    confirmCallBack = self.ShowUserCenter,
    cancelCallBack = self._OnGuestBindCancel,
    luaObject = self
  })
end

function s_CSM_P_PaymentSystem:_OnGuestBindCancel()
  _SP.Logger.Log("s_CSM_P_PaymentSystem:_OnGuestBindCancel")
end

function s_CSM_P_PaymentSystem:ShowUserCenter()
  if _SP.HESDKExt == nil then
    _SP.Logger.LogWarn("s_CSM_P_PaymentSystem:ShowUserCenter _SP.HESDKExt is nil")
    self:_ShowUserCenterFailedToast()
    return
  end
  if self._bShowUserCenter then
    _SP.Logger.Log("s_CSM_P_PaymentSystem:ShowUserCenter already showing")
    return
  end
  self._bShowUserCenter = _SP.HESDKExt:ShowProfileCenter(self._OnUserCenterResultFunc)
  _SP.Logger.Log("s_CSM_P_PaymentSystem:ShowUserCenter IsShowProfileCenter=%s", tostring(self._bShowUserCenter))
end

function s_CSM_P_PaymentSystem:_OnUserCenterResult(States, Message)
  _SP.Logger.Log("s_CSM_P_PaymentSystem:_OnUserCenterResult States=%s, Message=%s", tostring(States), tostring(Message))
  self._bShowUserCenter = false
  if (tonumber(States) or UserCenterFailedOpenState) == UserCenterFailedOpenState then
    self:_ShowUserCenterFailedToast()
  end
end

function s_CSM_P_PaymentSystem:_ShowUserCenterFailedToast()
  local PopupModule = self:GetOtherSubModule("Popup")
  if not PopupModule then
    _SP.Logger.LogError("s_CSM_P_PaymentSystem:_ShowUserCenterFailedToast PopupModule is nil")
    return
  end
  local PopupSystem = PopupModule:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    _SP.Logger.LogError("s_CSM_P_PaymentSystem:_ShowUserCenterFailedToast PopupSystem is nil")
    return
  end
  PopupSystem:ShowToastWidgetByID(UserCenterFailedToastID)
end

function s_CSM_P_PaymentSystem:_CheckPaySystemEnable()
  local PayMentSystemType = _SP.SystemFunctionController.Config.SystemFunctionType.PayMentSystem
  if _SP.SystemFunctionController:IsSystemFunctionEnable(PayMentSystemType) then
    return true
  end
  _SP.Logger.LogWarn("s_CSM_P_PaymentSystem:_CheckPaySystemEnable PayMentSystem disabled")
  local PopupModule = self:GetOtherSubModule("Popup")
  if not PopupModule then
    _SP.Logger.LogError("s_CSM_P_PaymentSystem:_CheckPaySystemEnable PopupModule is nil")
    return false
  end
  PopupModule:ShowToastWidgetByID(PaySystemDisabledToastID)
  return false
end

function s_CSM_P_PaymentSystem:Pay(goodsID)
  local paymentSystem = _SP.PaymentSystem
  if not paymentSystem then
    _SP.Logger.LogError("[Payment]s_CSM_P_PaymentSystem:Pay _SP.PaymentSystem is nil")
    return
  end
  if not self:_CheckPaySystemEnable() then
    return -1
  end
  if not self:_CheckGuestBindBeforePay() then
    return -1
  end
  local goodsName = self:_ResolveGoodsName(goodsID)
  _SP.Logger.LogFormat("s_CSM_P_PaymentSystem:Pay PayCall goodsID=%s goodsName=%s", tostring(goodsID), goodsName)
  local payRet = paymentSystem:PayCall(goodsID, goodsName)
  if -1 ~= payRet then
    self:_ShowMaskingUI()
  end
  return payRet
end

function s_CSM_P_PaymentSystem:_ShowMaskingUI()
  if self._MaskingUIHandle then
    _SP.Logger.Log("s_CSM_P_PaymentSystem:_ShowMaskingUI: already showing, return")
    return
  end
  self._bMaskingCloseRequested = false
  self._MaskingUIHandle = _SP.SystemFunctionController:SwitchFloatingGroup("CommonMaskingUI", "CommonMaskingUI", nil)
  _SP.Logger.Log("s_CSM_P_PaymentSystem:_ShowMaskingUI: SwitchFloatingGroup handle: %s", self._MaskingUIHandle)
  if self._MaskingUIHandle then
    self._MaskingSwitchFinishBindID = self._MaskingUIHandle:RegisterSwitchFinish(self, self._OnMaskingSwitchFinish)
  end
end

function s_CSM_P_PaymentSystem:_OnMaskingSwitchFinish(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
  if not self._bMaskingCloseRequested then
    return
  end
  _SP.Logger.Log("s_CSM_P_PaymentSystem:_OnMaskingSwitchFinish: close requested during switching, exit")
  self:_DoExitMaskingUI()
end

function s_CSM_P_PaymentSystem:_CloseMaskingUI()
  if not self._MaskingUIHandle then
    _SP.Logger.Log("s_CSM_P_PaymentSystem:_CloseMaskingUI: no handle, return")
    return
  end
  if self._MaskingUIHandle:IsSwitching() then
    _SP.Logger.Log("s_CSM_P_PaymentSystem:_CloseMaskingUI: switching, set close requested")
    self._bMaskingCloseRequested = true
    return
  end
  self:_DoExitMaskingUI()
  _SP.Logger.Log("s_CSM_P_PaymentSystem:_CloseMaskingUI: exit")
end

function s_CSM_P_PaymentSystem:_DoExitMaskingUI()
  self._bMaskingCloseRequested = false
  if self._MaskingUIHandle then
    _SP.Logger.Log("s_CSM_P_PaymentSystem:_DoExitMaskingUI: OnSystemSystemExit")
    local handle = self._MaskingUIHandle
    self._MaskingUIHandle = nil
    if self._MaskingSwitchFinishBindID then
      handle:UnRegisterSwitchFinish(self._MaskingSwitchFinishBindID)
      self._MaskingSwitchFinishBindID = nil
    end
    handle:OnSystemExit()
  end
end

function s_CSM_P_PaymentSystem:_GetMaskingSystem()
  local maskingModule = self:GetOtherSubModule("CommonMaskingUI")
  if not maskingModule then
    return nil
  end
  return maskingModule:GetSubModuleSystem("MaskingUISystem")
end

function s_CSM_P_PaymentSystem:OnSystemFunctionActive(_Param)
  if self._bMaskingCloseRequested then
    self._bMaskingCloseRequested = false
    if self._MaskingFuncHandle then
      self._MaskingFuncHandle:OnSystemFunctionActiveFinish()
    end
    self:_DoExitMaskingUI()
    return
  end
  local maskingSystem = self:_GetMaskingSystem()
  if maskingSystem then
    maskingSystem:ShowBg()
  end
end

function s_CSM_P_PaymentSystem:OnSystemFunctionDeActive(_Param)
  local maskingSystem = self:_GetMaskingSystem()
  local bWasShown = nil ~= maskingSystem and maskingSystem:HideBg() or false
  if not bWasShown and self._MaskingFuncHandle then
    self._MaskingFuncHandle:OnSystemFunctionDeActiveFinish()
  end
end

function s_CSM_P_PaymentSystem:GetGoodsID(chargeType, subID)
  if not self.ChargeIDByTypeSubID then
    _SP.Logger.LogError("[payment] s_CSM_P_PaymentSystem:GetGoodsID ChargeIDByTypeSubID is nil !")
    return nil
  end
  if not self.ChargeIDByTypeSubID[chargeType] then
    _SP.Logger.LogError("[payment] s_CSM_P_PaymentSystem:GetGoodsID self.ChargeIDByTypeSubID[chargeType] is nil  chargeType: %s", tostring(chargeType))
    return nil
  end
  if not self.ChargeIDByTypeSubID[chargeType][subID] then
    _SP.Logger.LogError("[payment] s_CSM_P_PaymentSystem:GetGoodsID self.ChargeIDByTypeSubID[chargeType][subID] is nil  chargeType: %s, subID: %s", tostring(chargeType), tostring(subID))
    return nil
  end
  local chargeID = self.ChargeIDByTypeSubID[chargeType][subID]
  _SP.Logger.LogFormat("[payment] s_CSM_P_PaymentSystem:GetGoodsID chargeType: %s, subID: %s, chargetID: %s", tostring(chargeType), tostring(subID), tostring(chargeID))
  return chargeID
end

function s_CSM_P_PaymentSystem:GetGoodsInfo(goodsID)
  local paymentSystem = _SP.PaymentSystem
  if not paymentSystem then
    _SP.Logger.LogError("[Payment]s_CSM_P_PaymentSystem:GetGoodsInfo _SP.PaymentSystem is nil")
    return
  end
  local goodsInfo = paymentSystem:GetGoodsInfo(goodsID)
  _SP.Logger.LogTable("s_CSM_P_PaymentSystem:GetGoodsInfo goodsID=" .. tostring(goodsID) .. " goodsInfo", goodsInfo)
  return goodsInfo
end

function s_CSM_P_PaymentSystem:GetGoodsPrice(goodsID)
  local paymentSystem = _SP.PaymentSystem
  if not paymentSystem then
    _SP.Logger.LogError("[Payment]s_CSM_P_PaymentSystem:GetGoodsPrice _SP.PaymentSystem is nil")
    return nil
  end
  local goodsInfo = paymentSystem:GetGoodsInfo(goodsID)
  if not goodsInfo then
    _SP.Logger.LogError("[Payment]s_CSM_P_PaymentSystem:GetGoodsPrice goodsInfo(goodsID = %s) is nil", tostring(goodsID))
    return nil
  end
  local price
  if not goodsInfo.ShowPrice or goodsInfo.ShowPrice == nil or goodsInfo.ShowPrice == "" then
    _SP.Logger.LogWarn("[Payment]s_CSM_P_PaymentSystem:GetGoodsPrice goodsInfo(goodsID = %s) ShowPrice field is nil, fallback to GetFormattedPrice", tostring(goodsID))
    price = self:GetFormattedPrice(goodsID)
  else
    price = goodsInfo.ShowPrice
  end
  _SP.Logger.LogFormat("[Payment]s_CSM_P_PaymentSystem:GetGoodsPrice goodsID=%s price=%s", tostring(goodsID), tostring(price))
  return price
end

function s_CSM_P_PaymentSystem:GetCurrencySymbol()
  local paymentSystem = _SP.PaymentSystem
  if not paymentSystem then
    _SP.Logger.LogError("[Payment]s_CSM_P_PaymentSystem:GetCurrencySymbol _SP.PaymentSystem is nil")
    return
  end
  local symbol = paymentSystem:GetCurrencySymbol()
  _SP.Logger.LogTable("s_CSM_P_PaymentSystem:GetCurrencySymbol: GetCurrencySymbol().symbol", symbol)
  return symbol
end

function s_CSM_P_PaymentSystem:RegisterPayDone(luaobject, callback, ...)
  return self.OnPayDoneDelegate:Register(luaobject, callback, ...)
end

function s_CSM_P_PaymentSystem:UnRegisterPayDone(bindID)
  self.OnPayDoneDelegate:UnRegister(bindID)
end

function s_CSM_P_PaymentSystem:RegisterPayShipped(luaobject, callback, ...)
  return self.OnPayShippedDelegate:Register(luaobject, callback, ...)
end

function s_CSM_P_PaymentSystem:UnRegisterPayShipped(bindID)
  self.OnPayShippedDelegate:UnRegister(bindID)
end

function s_CSM_P_PaymentSystem:_GetPayLimitValues(errorCode, LimitValues)
  local values = {n = 0}
  if not errorCode or not LimitValues then
    return values
  end
  local TableType = _SP.DataManager.DBConfig.TableType.C_PayMentErrorTransTable
  local errorTransRow = _SP.DataManager:GetTableRowByID(TableType, errorCode)
  if not errorTransRow or type(errorTransRow.PayMentErrorType) ~= "table" then
    return values
  end
  for _, enumType in ipairs(errorTransRow.PayMentErrorType) do
    values.n = values.n + 1
    values[values.n] = LimitValues[enumType]
  end
  return values
end

function s_CSM_P_PaymentSystem:_ShowPayResultToast(ContentID, LimitValues, DisplayCode)
  local PopupModule = self:GetOtherSubModule("Popup")
  if not PopupModule then
    return
  end
  local CID = tonumber(ContentID)
  if not CID then
    return
  end
  local content = GetTransTextOrNil(CID)
  if nil == content then
    _SP.Logger.LogError("s_CSM_P_PaymentSystem:_ShowPayResultToast no lang text for id[%s]", tostring(CID))
    return
  end
  local values = self:_GetPayLimitValues(CID, LimitValues)
  if values.n > 0 then
    local args = {}
    for i = 1, values.n do
      args[i] = tostring(math.floor(tonumber(values[i]) or 0))
    end
    content = UE.USPFunctionLibrary.FormatText_CPP(content, table.unpack(args, 1, values.n))
  end
  local code = tonumber(DisplayCode)
  if code then
    content = content .. string.format(CODE_SUFFIX_FORMAT, math.abs(code))
  end
  PopupModule:OnOpenDialog({
    title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014),
    content = content,
    isNotShowClose = true
  })
end

function s_CSM_P_PaymentSystem:_IsNoPopupErrorCode(code)
  local TableType = _SP.DataManager.DBConfig.TableType.C_PayMentNoPopupErrorTable
  if not TableType or type(code) ~= "number" then
    return false
  end
  return _SP.DataManager:GetTableRowByID(TableType, code) ~= nil
end

function s_CSM_P_PaymentSystem:_ResolveSDKTip(code, limitValues)
  if self:_IsNoPopupErrorCode(code) then
    return nil
  end
  if nil == GetTransTextOrNil(code) then
    _SP.Logger.LogWarn("s_CSM_P_PaymentSystem:_ResolveSDKTip unknown sdk code[%s], fallback to %s", tostring(code), tostring(PAYMENT_UNKNOWN_CODE))
    return {TextID = PAYMENT_UNKNOWN_CODE, DisplayCode = code}
  end
  return {
    TextID = code,
    LimitValues = limitValues,
    DisplayCode = code
  }
end

function s_CSM_P_PaymentSystem:_ResolveServerTip(code)
  if self:_IsNoPopupErrorCode(code) then
    return nil
  end
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ErrorCodeTransID, code)
  local transID = row and tonumber(row.TransID)
  if transID and transID > 0 and nil ~= GetTransTextOrNil(transID) then
    return {TextID = transID, DisplayCode = code}
  end
  if nil ~= GetTransTextOrNil(code) then
    return {TextID = code, DisplayCode = code}
  end
  _SP.Logger.LogWarn("s_CSM_P_PaymentSystem:_ResolveServerTip unknown server code[%s], trans_id[%s], fallback to %s", tostring(code), tostring(transID), tostring(PAYMENT_UNKNOWN_CODE))
  return {TextID = PAYMENT_UNKNOWN_CODE, DisplayCode = code}
end

function s_CSM_P_PaymentSystem:_ResolvePayResult(state, errorCode, limitValues)
  if state == _SP.PaymentSystem.PayState.Success then
    return 0, nil
  end
  local code = tonumber(errorCode)
  if 0 == code then
    code = nil
  end
  local rule = GetPayStateRules()[state]
  if nil == rule then
    _SP.Logger.LogWarn("s_CSM_P_PaymentSystem:_ResolvePayResult unknown state=%s errorCode=%s", tostring(state), tostring(errorCode))
    return code or GENERAL_FAIL_TEXT_ID, nil
  end
  if rule.Source == ECodeSource.Client then
    return rule.TextID, {
      TextID = rule.TextID
    }
  end
  if nil == code then
    if rule.SilentWithoutCode then
      return GENERAL_FAIL_TEXT_ID, nil
    end
    return GENERAL_FAIL_TEXT_ID, {TextID = GENERAL_FAIL_TEXT_ID}
  end
  if rule.Source == ECodeSource.SDK then
    return code, self:_ResolveSDKTip(code, limitValues)
  end
  return code, self:_ResolveServerTip(code)
end

function s_CSM_P_PaymentSystem:_ShowPayTip(tip)
  if nil == tip then
    return
  end
  self:_ShowPayResultToast(tip.TextID, tip.LimitValues, tip.DisplayCode)
end

function s_CSM_P_PaymentSystem:OnPayDone(state, errorCode, message, remainPaymentAmount, paymentSingleLimit, paymentDailyAmount, paymentMonthAmount)
  _SP.Logger.LogFormat("s_CSM_P_PaymentSystem:OnPayDone state=%s, errorCode=%s, message=%s, remainPaymentAmount=%s, paymentSingleLimit=%s, paymentDailyAmount=%s, paymentMonthAmount=%s", tostring(state), tostring(errorCode), tostring(message), tostring(remainPaymentAmount), tostring(paymentSingleLimit), tostring(paymentDailyAmount), tostring(paymentMonthAmount))
  self:_CloseMaskingUI()
  local LimitValues = {
    remainPaymentAmount,
    paymentSingleLimit,
    paymentDailyAmount,
    paymentMonthAmount
  }
  local retCode, tip = self:_ResolvePayResult(state, errorCode, LimitValues)
  local payLimit
  if tip and tip.LimitValues then
    local payLimitValues = self:_GetPayLimitValues(tip.TextID, tip.LimitValues)
    payLimit = payLimitValues.n > 0 and payLimitValues[1] or nil
  end
  self.OnPayDoneDelegate:Broadcast({
    ret = retCode,
    state = state,
    payLimit = payLimit
  })
  self:_ShowPayTip(tip)
end

function s_CSM_P_PaymentSystem:OnPayShipped(result, goodsID)
  _SP.Logger.LogFormat("s_CSM_P_PaymentSystem:OnPayShipped result=%s, goodsID=%s", tostring(result), tostring(goodsID))
  self.OnPayShippedDelegate:Broadcast(result, goodsID)
  local code = tonumber(result)
  if code and 0 ~= code then
    self:_ShowPayTip(self:_ResolveServerTip(code))
  end
end

function s_CSM_P_PaymentSystem:OnQuertProduct(PayTable)
  if self.NetDataWaitingHandle then
    self.NetDataWaitingHandle:OnWaitingOver()
  end
  if nil == PayTable then
    _SP.Logger.LogError("[Payment]s_CSM_P_PaymentSystem:OnQuertProduct PayTable is nil")
  end
end

function s_CSM_P_PaymentSystem:RegisterQuertProductDelegate(luaobject, callback, ...)
  return self.OnQuertProductDelegate:Register(luaobject, callback, ...)
end

function s_CSM_P_PaymentSystem:UnRegisterQuertProductDelegate(bindID)
  self.OnQuertProductDelegate:UnRegister(bindID)
end

function s_CSM_P_PaymentSystem:InitFiatCurrencyTable()
  self.FiatCurrencyTable_Common = {}
  self.FiatCurrencyTable_PlayStation = {}
  self.FiatCurrencyTable_Epic = {}
  self.FiatCurrencyTable_Common = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FiatCurrencyTable_Common)
  if not self.FiatCurrencyTable_Common then
    _SP.Logger.LogCfgError("P_FiatCurrencyTable_Common", nil, nil, "[payment] PaymentSystem:InitFiatCurrencyTable failed , P_FiatCurrencyTable_Common is nil")
    return
  end
  self.FiatCurrencyTable_PlayStation = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FiatCurrencyTable_PlayStation)
  if not self.FiatCurrencyTable_PlayStation then
    _SP.Logger.LogCfgError("P_FiatCurrencyTable_PlayStation", nil, nil, "[payment] PaymentSystem:InitFiatCurrencyTable failed , P_FiatCurrencyTable_PlayStation is nil")
    return
  end
  self.FiatCurrencyTable_Epic = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FiatCurrencyTable_Epic)
  if not self.FiatCurrencyTable_Epic then
    _SP.Logger.LogCfgError("P_FiatCurrencyTable_Epic", nil, nil, "[payment] PaymentSystem:InitFiatCurrencyTable failed , P_FiatCurrencyTable_Epic is nil")
    return
  end
end

function s_CSM_P_PaymentSystem:GetFakePriceByID(ID)
  local ChannelName = _SP.PaymentSystem:GetChannelName()
  local Region = _SP.PaymentSystem:GetRegion()
  if not ChannelName or not Region then
    return nil
  end
  local FakePrice
  if ChannelName == ChannelNameTable.epic then
    FakePrice = self.FiatCurrencyTable_Epic[ID]
  elseif ChannelName == ChannelNameTable.psn then
    FakePrice = self.FiatCurrencyTable_PlayStation[ID]
  else
    FakePrice = self.FiatCurrencyTable_Common[ID]
  end
  if not FakePrice then
    return nil
  end
  if not FakePrice[Region] then
    return nil
  end
  return FakePrice[Region] or nil
end

function s_CSM_P_PaymentSystem:GetPS5GoodsInfo()
  local goodsInfo = _SP.PaymentSystem:GetGoodsInfo(self.PS5GoodsID)
  if not goodsInfo then
    _SP.Logger.LogError("[payment] s_CSM_P_PaymentSystem:GetPS5GoodsInfo no PSN_Name or PSN_Desc in P_ChargeTable, goodsID=%s", tostring(self.PS5GoodsID))
    return nil
  end
  return goodsInfo
end

function s_CSM_P_PaymentSystem:GetPS5ShowInfo()
  local ret = {Title = "", Content = ""}
  local goodsInfo = self:GetPS5GoodsInfo()
  if not goodsInfo then
    _SP.Logger.LogError("[payment] s_CSM_P_PaymentSystem:GetPS5ShowInfo no PSN_Name or PSN_Desc in P_ChargeTable, goodsID=%s", tostring(self.PS5GoodsID))
    return ret
  end
  ret.Title = goodsInfo.PSN_Name or ""
  ret.Content = goodsInfo.PSN_Desc or ""
  _SP.Logger.LogFormat("s_CSM_P_PaymentSystem:GetPS5ShowInfo PS5GoodsID=%s, Title=%s, Content=%s", tostring(self.PS5GoodsID), ret.Title, ret.Content)
  return ret
end

function s_CSM_P_PaymentSystem:ShowPS5Popup()
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    local args = {}
    args.subPopupType = PopupModule.SubPopupType.DetailsLarge
    local goodsInfo = self:GetPS5ShowInfo()
    args.title = goodsInfo.Title or ""
    args.content = goodsInfo.Content or ""
    args.cancelCallBack = self.CloseExitPopup
    args.confirmCallBack = self.PayForPS5
    args.luaObject = self
    PopupModule:OnOpenDialog(args)
  end
end

function s_CSM_P_PaymentSystem:CloseExitPopup()
end

function s_CSM_P_PaymentSystem:PayForPS5()
  local paymentSystem = _SP.PaymentSystem
  if not paymentSystem then
    _SP.Logger.LogError("[Payment]s_CSM_P_PaymentSystem:Pay _SP.PaymentSystem is nil")
    return
  end
  _SP.Logger.LogFormat("s_CSM_P_PaymentSystem:Pay PayForPS5 goodsID=%s goodsName=%s", tostring(self.PS5GoodsID), tostring(self.PS5GoodsName))
  local goodsInfo = self:GetPS5GoodsInfo()
  if not goodsInfo then
    _SP.Logger.LogError("[payment] s_CSM_P_PaymentSystem:PayForPS5 no PSN_Name or PSN_Desc in P_ChargeTable, goodsID=%s", tostring(self.PS5GoodsID))
    return
  end
  paymentSystem:PayCall(self.PS5GoodsID, goodsInfo.PSN_Name or "")
end

function s_CSM_P_PaymentSystem:GetFormattedPrice(Goods_id, Goods_id2)
  _SP.Logger.LogFormat("s_CSM_P_PaymentSystem:GetFormattedPrice Goods_id=%s, Goods_id2=%s", tostring(Goods_id), tostring(Goods_id2))
  return _SP.PaymentSystem:GetFormattedPrice(Goods_id, Goods_id2)
end

return s_CSM_P_PaymentSystem
