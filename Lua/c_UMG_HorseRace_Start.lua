local c_UMG_HorseRace_Start = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HorseRace_Start:OnInitialize()
end

function c_UMG_HorseRace_Start:OnUnInitialize()
end

function c_UMG_HorseRace_Start:OnShow()
end

function c_UMG_HorseRace_Start:OnHidden()
end

function c_UMG_HorseRace_Start:Common_In_OnAnimationEnd()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_HorseRace_Start
