# IDEAS:
# - Constructors: from_datetime_dict()
# - Converters: to_timestamp(), to_datetime_dict()
# BAD IDEAS:
# - Use now() only in TimestampData to incentivize correct class usage.

## @experimental: This class could change.
## Some datetime that can be passed as function argument and returned as function result.
##
##[br][br][note]It is recommended to use this for functions that require datetime data. If you want to save this data, use [TimestampData].[/note]
##[br][br][note]This assumes that the [DateInfo] and [TimeInfo] classes exist.[/note]

class_name DateTimeInfo extends RefCounted


#region variables
var date: DateInfo
var time: TimeInfo
#endregion variables
