import 'package:flutter/material.dart';

class SettingsListTile extends StatelessWidget {
  const SettingsListTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.iconContainerColor,
    required this.onTap
    });


    final String title;
    final String? subtitle;
    final IconData icon;
    final Color iconContainerColor;
    final Function() onTap;



  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(title),
        leading: Container(
         height: 40,
        width: 40,
          decoration: BoxDecoration(
            color: iconContainerColor,
            borderRadius: BorderRadius.circular(10)
          ),
          child: Icon(icon,color: Colors.white,),
        ),
        subtitle: subtitle != null ? Text(
          subtitle!,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ) : null,
      
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 15,
          
          ),
      ),
    );
  }
}