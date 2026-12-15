local LOG_LEVEL = {
  DEBUG = 1,
  WARN = 2,
  ERROR = 3
}
local log_enabled = {
  [LOG_LEVEL.DEBUG] = true,
  [LOG_LEVEL.WARN] = true,
  [LOG_LEVEL.ERROR] = true
}
LogConfig = {LEVEL = LOG_LEVEL, ENABLED = log_enabled}
return LogConfig
