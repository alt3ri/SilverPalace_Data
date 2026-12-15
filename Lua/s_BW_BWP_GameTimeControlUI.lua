local s_BW_GTCUI_GameTimeControlUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_GTCUI_GameTimeControlUI:OnConstruct()
end

function s_BW_GTCUI_GameTimeControlUI:OnInitialize()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.GameTimeControlUI,
    AudioID = 0,
    WidgetName = "UMG_BigWorld_ProactiveTimeManagement"
  })
  self.GameBigWorldTimeModule = self:GetOtherSubModule("GameBigWorldTime")
  if not self.GameBigWorldTimeModule then
    _SP.Logger.LogWarn("s_BW_GTCUI_GameTimeControlUI:PushGameTimeWeather GameBigWorldTimeModule not found")
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader("GameTimeControlUI")
end

function s_BW_GTCUI_GameTimeControlUI:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function s_BW_GTCUI_GameTimeControlUI:OnSystemFunctionActive(Params)
  self.GuideParams = Params.ObserverParams ~= nil and Params.ObserverParams.Guide_Highlight or nil
  self.ParentSubModule:OpenWidget("UMG_BigWorld_ProactiveTimeManagement")
end

function s_BW_GTCUI_GameTimeControlUI:OnGuideAction(ActionName)
  if self.GuideParams == nil or self.GuideParams.Params[1] ~= ActionName then
    return
  end
  self.GuideParams.Callback()
end

function s_BW_GTCUI_GameTimeControlUI:OnSystemFunctionDeActive()
  self.ParentSubModule:CloseWidget("UMG_BigWorld_ProactiveTimeManagement")
end

function s_BW_GTCUI_GameTimeControlUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function s_BW_GTCUI_GameTimeControlUI:GetTimePeriodItemAngles()
  if not self.TimePeriodItemAngleTab then
    self.TimePeriodItemAngleTab = {}
    local GameTimeTabLen = self:GetTimePeriodListLen()
    local D_Angle = 360 / GameTimeTabLen
    GameTimeTabLen = GameTimeTabLen - 1
    for i = 0, GameTimeTabLen do
      self.TimePeriodItemAngleTab[i + 1] = D_Angle * i
    end
  end
  return self.TimePeriodItemAngleTab
end

function s_BW_GTCUI_GameTimeControlUI:GetTimePeriodListLen()
  if self.GameTimeTabLen then
    return self.GameTimeTabLen
  end
  local P_GameTimeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GameTimeTable) or {}
  self.GameTimeTabLen = _SP.SPUtil.CountTableNum(P_GameTimeTable)
  return self.GameTimeTabLen
end

function s_BW_GTCUI_GameTimeControlUI:GetTimePeriodItemIconByID(ID)
  local C_GameTimeTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GameTimeTable, ID)
  if not C_GameTimeTableRow then
    return nil
  end
  return C_GameTimeTableRow.Icon
end

function s_BW_GTCUI_GameTimeControlUI:GetTimeWeatherDescByID(PeriodId, WeatherId)
  local C_TimeWeatherDesc = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TimeWeatherDesc)
  if not C_TimeWeatherDesc then
    return nil
  end
  for _, v in pairs(C_TimeWeatherDesc) do
    if v.PeriodID == PeriodId and v.Weather == WeatherId then
      return v.Desc
    end
  end
  return nil
end

function s_BW_GTCUI_GameTimeControlUI:GetOptionList()
  if not self.GameBigWorldTimeModule then
    _SP.Logger.LogWarn("s_BW_GTCUI_GameTimeControlUI:GetOptionList GameBigWorldTimeModule not found")
    return nil
  end
  local CurrentTime = self.GameBigWorldTimeModule:GetCurrentGameTime()
  if nil == CurrentTime then
    _SP.Logger.LogWarn("s_BW_GTCUI_GameTimeControlUI:GetOptionList current game time is nil")
    return nil
  end
  local SelecttableTimeList = {}
  local TimeRemainder = CurrentTime % 60
  local TempTime = CurrentTime - TimeRemainder
  for i = 1, self.SubModuleConfig.MaxPushHour do
    local Option = {
      Time = TempTime + i * 60
    }
    Option.TimePeriod = self.GameBigWorldTimeModule:CalcTimePeriod(Option.Time)
    if Option.TimePeriod then
      Option.WeatherList = self.GameBigWorldTimeModule:GetPeriodWeather(Option.TimePeriod)
    end
    SelecttableTimeList[i] = Option
  end
  local CurIndex = 1
  local Length = _SP.SPUtil.CountTableNum(SelecttableTimeList)
  while true do
    local BeginIndex = CurIndex
    local EndIndex = BeginIndex
    if Length < BeginIndex then
      break
    end
    for i = BeginIndex, Length do
      if SelecttableTimeList[BeginIndex].TimePeriod ~= SelecttableTimeList[i].TimePeriod then
        break
      end
      EndIndex = i
    end
    local PrevOption = SelecttableTimeList[BeginIndex - 1]
    if PrevOption then
      for i = BeginIndex - 1, 0, -1 do
        if 0 == i or SelecttableTimeList[i].TimePeriod ~= PrevOption.TimePeriod then
          for ii = BeginIndex, EndIndex do
            SelecttableTimeList[ii].PrevPeriodOptionIndex = i + 1
          end
          break
        end
      end
    end
    local NextOption = SelecttableTimeList[EndIndex + 1]
    if NextOption then
      for i = BeginIndex, EndIndex do
        SelecttableTimeList[i].NextPeriodOptionIndex = EndIndex + 1
      end
    end
    CurIndex = EndIndex + 1
  end
  return SelecttableTimeList
end

function s_BW_GTCUI_GameTimeControlUI:PushGameTimeWeather(NewTime, NewWeather)
  if not self.GameBigWorldTimeModule then
    _SP.Logger.LogWarn("s_BW_GTCUI_GameTimeControlUI:PushGameTimeWeather GameBigWorldTimeModule not found")
    return
  end
  local CurrentTime = self.GameBigWorldTimeModule:GetCurrentGameTime()
  if nil == CurrentTime then
    _SP.Logger.LogWarn("s_BW_GTCUI_GameTimeControlUI:BuildSelectableTimeList current game time is nil")
    return nil
  end
  _SP.Logger.LogFormat("s_BW_GTCUI_GameTimeControlUI:PushGameTimeWeather, NewTime = %q, Weather = %q", NewTime, NewWeather)
  self.GameBigWorldTimeModule:RequestPushGameTimeWeather(NewTime, NewWeather)
end

function s_BW_GTCUI_GameTimeControlUI:SetIconAsync(IconPath, IconObject, ImgWidget, ImgWidgetIconName)
  if not (IconPath and ImgWidget) or not ImgWidgetIconName then
    return
  end
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, ImgWidget, ImgWidgetIconName)
end

function s_BW_GTCUI_GameTimeControlUI:OnLoadIcon(Texture, ImgWidget, ImgWidgetIconName)
  if nil == Texture then
    _SP.Logger.LogError("s_BW_GTCUI_GameTimeControlUI:OnLoadIcon IconObject is nil, ImgWidgetIconName=%s", tostring(ImgWidgetIconName))
    return
  end
  if ImgWidget then
    local ImageWidget = ImgWidget[ImgWidgetIconName]
    if ImageWidget then
      ImageWidget:SetBrushFromTexture(Texture)
    end
  end
end

return s_BW_GTCUI_GameTimeControlUI
