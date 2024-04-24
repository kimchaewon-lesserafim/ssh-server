include ../test_defines.mk

TARGET = run_test
SOURCES += $(wildcard ./*.c)
OBJECTS = $(addprefix $(OBJDIR)/,$(notdir $(SOURCES:.c=.o))) 

WRAP_FUNC=-Wl,--wrap=
MOCK_WRAP = amxp_proc_ctrl_new \
            amxp_proc_ctrl_start \
            amxp_proc_ctrl_stop \
            amxp_proc_ctrl_delete  \
            amxm_so_open \
            amxm_close_all \
            amxm_execute_function \
            netmodel_initialize \
            netmodel_cleanup \
            netmodel_openQuery_getFirstParameter \
            netmodel_closeQuery \
            amxb_get \
            amxb_be_who_has           


LDFLAGS += -g $(addprefix $(WRAP_FUNC),$(MOCK_WRAP))

include ../test_targets.mk
