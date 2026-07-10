# Подпроект: имя модуля = имя этого каталога (counter).
# Вся логика сборки — в общем common.mk в корне репозитория.
# Путь к common.mk ищется вверх по дереву: работает и для projects/<модуль>/,
# и для projects/<категория>/<модуль>/.
COMMON := $(firstword $(wildcard ../common.mk ../../common.mk ../../../common.mk ../../../../common.mk))
include $(COMMON)
