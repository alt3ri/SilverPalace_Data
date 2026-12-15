local c_W_Main_BP_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_W_Main_BP_Base:OnInitialize()
  _SP.Logger.LogWarn("c_W_Main_BP_Base:OnInitialize Please override this function on Controller")
end

function c_W_Main_BP_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_W_Main_BP_Base:OnUnInitialize Please override this function on Controller")
end

function c_W_Main_BP_Base:OnShow()
  _SP.Logger.LogWarn("c_W_Main_BP_Base:OnShow Please override this function on Controller")
end

function c_W_Main_BP_Base:OnHidden()
  _SP.Logger.LogWarn("c_W_Main_BP_Base:OnHidden Please override this function on Controller")
end

return c_W_Main_BP_Base
