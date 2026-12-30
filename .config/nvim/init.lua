require("options")
require("buffer-management")
require("console-log")
require("sql-writes")
require("packages")

-- Set the theme early and let Oil replace netrw before the initial buffer.
require("theme")
require("files")
-- after/plugin/setup.lua loads the remaining features after plugin scripts.
