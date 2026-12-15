local lt_SkillButton_PromptV3 = {}
local InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
lt_SkillButton_PromptV3.PromptInputType = {
  Press = 0,
  Hold = 1,
  Release = 2,
  ClickRepeatedly = 3
}
lt_SkillButton_PromptV3.CarrierKind = {
  FixedButton = "FixedButton",
  Dynamic = "Dynamic"
}
local LogicKeyNameMap, InputTypeNameMap

local function GetLogicKeyName(LogicKey)
  if nil == LogicKeyNameMap then
    LogicKeyNameMap = {}
    for Name, Value in pairs(InputLogicKey) do
      LogicKeyNameMap[Value] = Name
    end
  end
  return LogicKeyNameMap[LogicKey]
end

local function GetInputTypeName(InputType)
  if nil == InputTypeNameMap then
    InputTypeNameMap = {}
    for Name, Value in pairs(lt_SkillButton_PromptV3.PromptInputType) do
      InputTypeNameMap[Value] = Name
    end
  end
  return InputTypeNameMap[InputType]
end

local function SortByCaseIndex(PromptResultList)
  local SortedList = {}
  for Index = 1, #PromptResultList do
    local PromptResult = PromptResultList[Index]
    if type(PromptResult) == "table" then
      SortedList[#SortedList + 1] = {Index = Index, PromptResult = PromptResult}
    else
      _SP.Logger.LogWarn("lt_SkillButton_PromptV3:SortByCaseIndex invalid prompt result at index %s", tostring(Index))
    end
  end
  table.sort(SortedList, function(A, B)
    local CaseIndexA = A.PromptResult.CaseIndex
    local CaseIndexB = B.PromptResult.CaseIndex
    if nil == CaseIndexA or nil == CaseIndexB then
      if CaseIndexA == CaseIndexB then
        return A.Index < B.Index
      end
      return nil ~= CaseIndexA
    end
    if CaseIndexA == CaseIndexB then
      return A.Index < B.Index
    end
    return CaseIndexA < CaseIndexB
  end)
  return SortedList
end

function lt_SkillButton_PromptV3.BuildAssignList(PromptResultList, CarrierConfig)
  local AssignList = {
    PromptList = {},
    CarrierMap = {},
    TakenKeyWidgetList = {}
  }
  if type(PromptResultList) ~= "table" or 0 == #PromptResultList then
    return AssignList
  end
  CarrierConfig = CarrierConfig or {}
  local FixedButtonMap = CarrierConfig.FixedButtonMap or {}
  local FixedKeyMap = CarrierConfig.FixedKeyMap or {}
  local DynamicCarrierList = CarrierConfig.DynamicCarrierList or {}
  local SortedList = SortByCaseIndex(PromptResultList)
  local UsedCarrierMap = {}
  local UsedLogicKeyMap = {}
  
  local function TakeDynamicCarrier()
    for i = 1, #DynamicCarrierList do
      local CarrierName = DynamicCarrierList[i]
      if true ~= UsedCarrierMap[CarrierName] then
        UsedCarrierMap[CarrierName] = true
        return CarrierName
      end
    end
    return nil
  end
  
  for i = 1, #SortedList do
    local PromptResult = SortedList[i].PromptResult
    local LogicKey = PromptResult.LogicKey
    if nil == LogicKey then
      _SP.Logger.LogWarn("lt_SkillButton_PromptV3:BuildAssignList prompt result without LogicKey, CaseIndex : %s", tostring(PromptResult.CaseIndex))
    elseif true == UsedLogicKeyMap[LogicKey] then
      _SP.Logger.LogWarn("lt_SkillButton_PromptV3:BuildAssignList duplicated LogicKey : %s", tostring(GetLogicKeyName(LogicKey) or LogicKey))
    else
      UsedLogicKeyMap[LogicKey] = true
      local PromptItem = {
        CaseIndex = PromptResult.CaseIndex,
        LogicKey = LogicKey,
        LogicKeyName = GetLogicKeyName(LogicKey),
        InputType = PromptResult.InputType,
        InputTypeName = GetInputTypeName(PromptResult.InputType),
        IsNoneFX = PromptResult.IsNoneFX,
        CountdownMs = PromptResult.CountdownMs,
        CountdownRemainingMs = PromptResult.CountdownRemainingMs,
        IsPromptActive = PromptResult.IsPromptActive ~= false,
        IsTemporarySkillIcon = true == PromptResult.IsTemporarySkillIcon,
        TemporarySkillIconPath = PromptResult.TemporarySkillIconPath
      }
      PromptItem.CountdownPercent = lt_SkillButton_PromptV3.GetCountdownPercent(PromptItem)
      if nil ~= FixedButtonMap[LogicKey] then
        PromptItem.CarrierKind = lt_SkillButton_PromptV3.CarrierKind.FixedButton
        PromptItem.CarrierName = FixedButtonMap[LogicKey]
      else
        local CarrierName = TakeDynamicCarrier()
        if nil ~= CarrierName then
          PromptItem.CarrierKind = lt_SkillButton_PromptV3.CarrierKind.Dynamic
          PromptItem.CarrierName = CarrierName
          local KeyWidgetName = FixedKeyMap[LogicKey]
          if nil ~= KeyWidgetName then
            AssignList.TakenKeyWidgetList[#AssignList.TakenKeyWidgetList + 1] = KeyWidgetName
          end
        end
      end
      AssignList.PromptList[#AssignList.PromptList + 1] = PromptItem
      if nil ~= PromptItem.CarrierName then
        AssignList.CarrierMap[PromptItem.CarrierName] = PromptItem
      end
    end
  end
  return AssignList
end

function lt_SkillButton_PromptV3.BuildSignature(AssignList)
  local Parts = {}
  for i = 1, #AssignList.PromptList do
    local PromptItem = AssignList.PromptList[i]
    Parts[#Parts + 1] = table.concat({
      tostring(PromptItem.CaseIndex),
      tostring(PromptItem.LogicKey),
      tostring(PromptItem.InputType),
      tostring(PromptItem.CountdownMs),
      tostring(PromptItem.IsPromptActive),
      tostring(PromptItem.IsTemporarySkillIcon),
      tostring(PromptItem.TemporarySkillIconPath),
      tostring(PromptItem.CarrierName)
    }, "|")
  end
  for i = 1, #AssignList.TakenKeyWidgetList do
    Parts[#Parts + 1] = "K:" .. AssignList.TakenKeyWidgetList[i]
  end
  return table.concat(Parts, ";")
end

function lt_SkillButton_PromptV3.GetCountdownPercent(PromptItem)
  local CountdownMs = PromptItem.CountdownMs
  local RemainingMs = PromptItem.CountdownRemainingMs
  if nil == CountdownMs or CountdownMs <= 0 or nil == RemainingMs then
    return 0
  end
  local Percent = RemainingMs / CountdownMs
  if Percent < 0 then
    return 0
  elseif Percent > 1 then
    return 1
  end
  return Percent
end

local CarrierIconImageNameList = {
  "Image_Icon",
  "Image_Icon_Disable"
}

function lt_SkillButton_PromptV3.GetCarrierWidget(Controller, CarrierName)
  return Controller.WidgetBP[CarrierName]
end

function lt_SkillButton_PromptV3.HasTemporaryIcon(PromptItem)
  return PromptItem.IsTemporarySkillIcon == true and PromptItem.TemporarySkillIconPath ~= nil and PromptItem.TemporarySkillIconPath ~= ""
end

function lt_SkillButton_PromptV3.WillApplyTemporaryIcon(PromptItem)
  return PromptItem.IsPromptActive ~= false and lt_SkillButton_PromptV3.HasTemporaryIcon(PromptItem)
end

function lt_SkillButton_PromptV3.LoadCarrierIcon(Controller, CarrierWidget, IconPath)
  if nil == CarrierWidget or nil == IconPath or "" == IconPath then
    return
  end
  for i = 1, #CarrierIconImageNameList do
    local ImageName = CarrierIconImageNameList[i]
    if nil ~= CarrierWidget[ImageName] then
      Controller.IconLoader:LoadIcon(IconPath, Controller, Controller.OnLoadSkillIcon, CarrierWidget, ImageName)
    end
  end
end

function lt_SkillButton_PromptV3.CaptureCarrierIconTexture(CarrierWidget)
  local TextureMap = {}
  if nil == CarrierWidget then
    return TextureMap
  end
  for i = 1, #CarrierIconImageNameList do
    local ImageName = CarrierIconImageNameList[i]
    local ImageIcon = CarrierWidget[ImageName]
    if nil ~= ImageIcon and nil ~= ImageIcon.Brush then
      TextureMap[ImageName] = ImageIcon.Brush.ResourceObject
    end
  end
  return TextureMap
end

function lt_SkillButton_PromptV3.RestoreCarrierIconTexture(CarrierWidget, TextureMap)
  if nil == CarrierWidget or nil == TextureMap then
    return
  end
  for ImageName, Texture in pairs(TextureMap) do
    local ImageIcon = CarrierWidget[ImageName]
    if nil ~= ImageIcon then
      ImageIcon:SetBrushResourceObject(Texture)
    end
  end
end

function lt_SkillButton_PromptV3.ApplyTemporaryIcon(Controller, CarrierWidget, PromptItem, AppliedInfo)
  if not lt_SkillButton_PromptV3.WillApplyTemporaryIcon(PromptItem) then
    return
  end
  if AppliedInfo.bTempIconApplied ~= true then
    AppliedInfo.PrevIconTextureMap = lt_SkillButton_PromptV3.CaptureCarrierIconTexture(CarrierWidget)
  end
  AppliedInfo.bTempIconApplied = true
  AppliedInfo.TempIconPath = PromptItem.TemporarySkillIconPath
  lt_SkillButton_PromptV3.LoadCarrierIcon(Controller, CarrierWidget, AppliedInfo.TempIconPath)
end

function lt_SkillButton_PromptV3.ReleaseTemporaryIcon(Controller, CarrierWidget, AppliedInfo)
  if nil == AppliedInfo or AppliedInfo.bTempIconApplied ~= true then
    return
  end
  lt_SkillButton_PromptV3.RestoreCarrierIconTexture(CarrierWidget, AppliedInfo.PrevIconTextureMap)
  if AppliedInfo.Kind == lt_SkillButton_PromptV3.CarrierKind.Dynamic then
    return
  end
  Controller:UpdateSkillIcon()
  for CarrierName, OtherAppliedInfo in pairs(Controller.PromptAppliedCarrierMap or {}) do
    if OtherAppliedInfo ~= AppliedInfo and OtherAppliedInfo.bTempIconApplied == true and nil ~= OtherAppliedInfo.TempIconPath then
      local OtherCarrierWidget = lt_SkillButton_PromptV3.GetCarrierWidget(Controller, CarrierName)
      lt_SkillButton_PromptV3.LoadCarrierIcon(Controller, OtherCarrierWidget, OtherAppliedInfo.TempIconPath)
    end
  end
end

function lt_SkillButton_PromptV3.ApplySpecialHandler(Controller, PromptItem, CarrierWidget)
  local SpecialHandler = Controller:GetPromptSpecialHandler(PromptItem.LogicKey)
  if nil == SpecialHandler then
    return false
  end
  return true == SpecialHandler(Controller, PromptItem, CarrierWidget)
end

return lt_SkillButton_PromptV3
