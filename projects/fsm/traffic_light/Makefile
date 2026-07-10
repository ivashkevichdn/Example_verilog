# Подпроект: имя модуля = имя этого каталога.
# Вся логика сборки — в общем common.mk в корне репозитория.
COMMON := $(firstword $(wildcard ../common.mk ../../common.mk ../../../common.mk ../../../../common.mk))
include $(COMMON)
