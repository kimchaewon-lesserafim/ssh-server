#include <stdlib.h>
#include <string.h>

#include <debug/sahtrace.h>

#include "dm_ssh_server.h"

#define UNKNOWN_TIME "0001-01-01T00:00:00Z"

static int ssh_server_update_status(amxd_object_t* server, const char* status) {
    amxd_trans_t transaction;
    int retval = 0;
    char* current_status = NULL;
    current_status = amxd_object_get_value(cstring_t, server, "Status", NULL);
    when_null(current_status, exit);

    if(strcmp(current_status, status) == 0) {
        goto exit;
    }

    SAH_TRACEZ_INFO(ME, "ssh_server_update_status: from %s to %s", current_status, status);
    amxd_trans_init(&transaction);
    amxd_trans_set_attr(&transaction, amxd_tattr_change_ro, true);
    amxd_trans_select_object(&transaction, server);

    amxd_trans_set_value(cstring_t, &transaction, "Status", status);
    retval = amxd_trans_apply(&transaction, ssh_server_get_dm());
    amxd_trans_clean(&transaction);
exit:
    free(current_status);
    return retval;
}

int ssh_server_update_internal_state(amxd_object_t* server, const char* status) {
    amxd_trans_t transaction;
    int retval = 0;
    amxc_ts_t now;
    char* current_status = NULL;
    current_status = amxd_object_get_value(cstring_t, server, "State", NULL);
    when_null(current_status, exit);

    SAH_TRACEZ_INFO(ME, "ssh_server_update_internal_state: %s", status);
    amxd_trans_init(&transaction);
    amxd_trans_set_attr(&transaction, amxd_tattr_change_ro, true);
    amxd_trans_select_object(&transaction, server);

    if(strcmp(status, "Disabled") == 0) {
        ssh_server_update_status(server, status);
        if((strcmp(current_status, "Running") == 0) ||
           (strcmp(current_status, "Enabled") == 0)) {
            amxd_trans_set_value(cstring_t, &transaction, "State", status);
        }
        amxd_trans_set_value(bool, &transaction, "Enable", false);
    } else if(strcmp(status, "Stopped") == 0) {
        if(strcmp(current_status, "Running") == 0) {
            ssh_server_update_status(server, "Disabled");
            amxd_trans_set_value(cstring_t, &transaction, "State", status);
        }
    } else {
        amxd_trans_set_value(cstring_t, &transaction, "State", status);

        if(strcmp(status, "Running") == 0) {
            ssh_server_update_status(server, "Enabled");
        } else {
            ssh_server_update_status(server, status);
        }
    }

    if(strcmp(status, "Running") == 0) {
        ssh_server_instance_t* ssh_server = (ssh_server_instance_t*) server->priv;
        amxp_proc_ctrl_t* dropbear_ctrl = (amxp_proc_ctrl_t*) ssh_server->proc_ctrl;

        amxc_ts_now(&now);
        amxd_trans_set_value(amxc_ts_t, &transaction, "ActivationDate", &now);
        if(dropbear_ctrl) {
            amxd_trans_set_value(uint32_t, &transaction,
                                 "PID", amxp_subproc_get_pid(dropbear_ctrl->proc));
        }
    } else {
        amxc_ts_parse(&now, UNKNOWN_TIME, strlen(UNKNOWN_TIME));
        amxd_trans_set_value(amxc_ts_t, &transaction, "ActivationDate", &now);
        amxd_trans_set_value(uint32_t, &transaction, "PID", 0);
    }
    retval = amxd_trans_apply(&transaction, ssh_server_get_dm());
    amxd_trans_clean(&transaction);
exit:
    free(current_status);
    return retval;
}
